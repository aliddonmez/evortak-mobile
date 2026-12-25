import Foundation
import PDFKit

// P-EV-47.1/2 — shared parser used on iOS and by the native fixture harness.
enum ExpensePDFInspection {
  static func pages(in data: Data) -> Int? {
    guard !data.isEmpty, data.count <= 1_048_576,
      let document = PDFDocument(data: data), !document.isLocked, !document.isEncrypted,
      document.pageCount > 0, document.pageCount <= 20 else { return nil }
    return document.pageCount
  }
}

#if canImport(Flutter) && canImport(UIKit)
import Flutter
import UIKit

final class EvOrtakDocuments {
  static func register(with registrar: FlutterPluginRegistrar) {
    FlutterMethodChannel(name: "evortak/documents", binaryMessenger: registrar.messenger())
      .setMethodCallHandler { call, result in
        guard call.method == "inspectPDF" else { result(FlutterMethodNotImplemented); return }
        guard let bytes = call.arguments as? FlutterStandardTypedData,
          let pages = ExpensePDFInspection.pages(in: bytes.data) else {
          result(FlutterError(code: "invalid-pdf", message: "PDF açılamadı. En fazla 20 sayfalık, şifresiz bir PDF seç.", details: nil)); return
        }
        result(["pages": pages])
      }
    registrar.register(ExpensePDFViewFactory(), withId: "evortak/pdf-document")
  }
}

private final class ExpensePDFViewFactory: NSObject, FlutterPlatformViewFactory {
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol { FlutterStandardMessageCodec.sharedInstance() }
  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    ExpensePDFPlatformView(frame: frame, arguments: args)
  }
}
private final class ExpensePDFPlatformView: NSObject, FlutterPlatformView {
  private let root: UIView
  init(frame: CGRect, arguments: Any?) {
    if let bytes = arguments as? FlutterStandardTypedData,
      ExpensePDFInspection.pages(in: bytes.data) != nil,
      let document = PDFDocument(data: bytes.data) {
      let pdf = PDFView(frame: frame)
      pdf.document = document
      pdf.displayMode = .singlePageContinuous
      pdf.displayDirection = .vertical
      pdf.autoScales = true
      pdf.minScaleFactor = 0.25
      pdf.maxScaleFactor = 8
      pdf.backgroundColor = .secondarySystemBackground
      pdf.accessibilityLabel = "Masraf belgesi. Sayfaları kaydır, iki parmakla yakınlaştır."
      root = pdf
    } else {
      let label = UILabel(frame: frame)
      label.numberOfLines = 0
      label.textAlignment = .center
      label.text = "PDF görüntülenemedi. Dosya bozuk veya şifreli olabilir."
      root = label
    }
    super.init()
  }
  func view() -> UIView { root }
}
#endif
