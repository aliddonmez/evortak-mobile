import Flutter
import UIKit
import Network
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let reminders = EvOrtakTaskReminders()
  private let networkStatus = EvOrtakNetworkStatus()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter, willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if notification.request.identifier.hasPrefix("evortak.task.") {
      completionHandler([.banner, .sound])
    } else {
      super.userNotificationCenter(center, willPresent: notification, withCompletionHandler: completionHandler)
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "EvOrtakDocuments") {
      EvOrtakDocuments.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "EvOrtakTaskReminders") {
      FlutterMethodChannel(name: "evortak/task-reminders", binaryMessenger: registrar.messenger())
        .setMethodCallHandler(reminders.handle)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "EvOrtakNetworkStatus") {
      FlutterEventChannel(name: "evortak/network-status", binaryMessenger: registrar.messenger())
        .setStreamHandler(networkStatus)
    }
  }
}

// P-EV-20.2: stream physical path hints, never claim Firestore is reachable.
private final class EvOrtakNetworkStatus: NSObject, FlutterStreamHandler {
  private var monitor: NWPathMonitor?
  private var generation = 0
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    generation += 1
    let ticket = generation
    let next = NWPathMonitor()
    monitor?.cancel()
    monitor = next
    next.pathUpdateHandler = { [weak self] path in
      DispatchQueue.main.async {
        guard let self = self, self.generation == ticket, self.monitor != nil else { return }
        events(path.status == .satisfied)
      }
    }
    next.start(queue: DispatchQueue(label: "evortak.network-status"))
    return nil
  }
  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    generation += 1
    monitor?.cancel()
    monitor = nil
    return nil
  }
}

// P-EV-28.2: scoped, device-local preferences and generation-safe native requests.
private final class EvOrtakTaskReminders {
  private let center = UNUserNotificationCenter.current()
  private let prefix = "evortak.task."
  private var scope = ""
  private var preference = ""
  private var generation = 0
  private var enabled: Bool { UserDefaults.standard.bool(forKey: "evortak.reminders." + preference) }
  private func stale(_ result: FlutterResult) {
    result(FlutterError(code: "stale", message: "Reminder scope changed", details: nil))
  }
  private func status(_ ticket: Int, _ result: @escaping FlutterResult) {
    center.getNotificationSettings { settings in
      DispatchQueue.main.async {
        guard ticket == self.generation else { self.stale(result); return }
        let allowed = [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus)
        result(["enabled": self.enabled, "permission": allowed ? "allowed" :
          settings.authorizationStatus == .notDetermined ? "notRequested" : "denied"])
      }
    }
  }
  private func clear(_ ticket: Int, done: @escaping () -> Void) {
    center.getPendingNotificationRequests { pending in
      DispatchQueue.main.async {
        guard ticket == self.generation else { done(); return }
        self.center.removePendingNotificationRequests(withIdentifiers:
          pending.map(\.identifier).filter { $0.hasPrefix(self.prefix) })
        self.center.getDeliveredNotifications { delivered in
          DispatchQueue.main.async {
            guard ticket == self.generation else { done(); return }
            self.center.removeDeliveredNotifications(withIdentifiers:
              delivered.map { $0.request.identifier }.filter { $0.hasPrefix(self.prefix) })
            done()
          }
        }
      }
    }
  }
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method == "settings" {
      let settingsURL: String
      if #available(iOS 16.0, *) { settingsURL = UIApplication.openNotificationSettingsURLString }
      else { settingsURL = UIApplication.openSettingsURLString }
      guard let url = URL(string: settingsURL) else {
        result(FlutterError(code: "settings", message: "Settings unavailable", details: nil)); return
      }
      UIApplication.shared.open(url) { success in
        result(success ? nil : FlutterError(code: "settings", message: "Settings unavailable", details: nil))
      }
      return
    }
    guard let args = call.arguments as? [String: Any], let nextScope = args["scope"] as? String else {
      result(FlutterError(code: "arguments", message: "Invalid reminder request", details: nil)); return
    }
    if call.method == "activate", let key = args["preference"] as? String {
      generation += 1
      scope = nextScope
      preference = key
      let ticket = generation
      clear(ticket) { self.status(ticket, result) }
      return
    }
    guard nextScope == scope else { stale(result); return }
    if call.method == "configure", let value = args["enabled"] as? Bool {
      generation += 1
      let ticket = generation
      if !value {
        UserDefaults.standard.set(false, forKey: "evortak.reminders." + preference)
        clear(ticket) { self.status(ticket, result) }
      } else {
        center.requestAuthorization(options: [.alert, .sound]) { _, error in
          DispatchQueue.main.async {
            guard ticket == self.generation else { self.stale(result); return }
            if error != nil {
              result(FlutterError(code: "permission", message: "Permission unavailable", details: nil)); return
            }
            self.center.getNotificationSettings { settings in
              DispatchQueue.main.async {
                guard ticket == self.generation else { self.stale(result); return }
                let allowed = [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus)
                UserDefaults.standard.set(allowed, forKey: "evortak.reminders." + self.preference)
                self.status(ticket, result)
              }
            }
          }
        }
      }
      return
    }
    guard call.method == "replace", let plan = args["plan"] as? [[String: Any]], plan.count <= 60 else {
      result(FlutterMethodNotImplemented); return
    }
    let ticket = generation
    center.getNotificationSettings { settings in
      DispatchQueue.main.async {
        guard ticket == self.generation else { self.stale(result); return }
        let allowed = [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus)
        let desired = self.enabled && allowed ? plan : []
        self.clear(ticket) {
          guard ticket == self.generation else { self.stale(result); return }
          // A unique batch prevents an old completion removing a new account's request.
          let batch = UUID().uuidString
          let group = DispatchGroup()
          var ids: [String] = []
          var failed = false
          for item in desired {
            guard let key = item["key"] as? String, let title = item["title"] as? String,
                  let milliseconds = item["at"] as? NSNumber else { failed = true; continue }
            let date = Date(timeIntervalSince1970: milliseconds.doubleValue / 1000)
            guard date > Date() else { continue }
            let id = self.prefix + batch + "." + key
            ids.append(id)
            let content = UNMutableNotificationContent()
            content.title = item["heading"] as? String ?? "Görev zamanı"
            content.body = title
            content.sound = .default
            var components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
            components.calendar = Calendar.current
            components.timeZone = Calendar.current.timeZone
            let request = UNNotificationRequest(identifier: id, content: content,
              trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false))
            group.enter()
            self.center.add(request) { error in
              DispatchQueue.main.async {
                if error != nil { failed = true }
                if ticket != self.generation { self.center.removePendingNotificationRequests(withIdentifiers: [id]) }
                group.leave()
              }
            }
          }
          group.notify(queue: .main) {
            guard ticket == self.generation else {
              self.center.removePendingNotificationRequests(withIdentifiers: ids)
              self.stale(result); return
            }
            if failed {
              self.center.removePendingNotificationRequests(withIdentifiers: ids)
              result(FlutterError(code: "schedule", message: "Reminder scheduling failed", details: nil))
            } else { result(ids.count) }
          }
        }
      }
    }
  }
}
