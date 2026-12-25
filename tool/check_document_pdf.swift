// P-EV-47.1/2: actual Apple PDFKit parser, synthetic local bytes only (macOS harness).
import AppKit
import PDFKit
import Foundation

@main struct DocumentPDFChecks {
  static func main() throws {
    let image = NSImage(size: NSSize(width: 320, height: 500), flipped: false) { rect in
      NSColor.white.setFill(); rect.fill()
      NSString(string: "EvOrtak synthetic document").draw(at: NSPoint(x: 20, y: 250), withAttributes: [.font: NSFont.systemFont(ofSize: 16)])
      return true
    }
    func make(_ count: Int) -> PDFDocument {
      let pdf = PDFDocument()
      for i in 0..<count { pdf.insert(PDFPage(image: image)!, at: i) }
      return pdf
    }
    var passed: [String] = []
    func check(_ label: String, _ condition: Bool) { precondition(condition, label); passed.append(label); print("PASS: \(label)") }
    for n in [1, 2, 20] { check("valid \(n) pages", ExpensePDFInspection.pages(in: make(n).dataRepresentation()!) == n) }
    check("21 pages rejected", ExpensePDFInspection.pages(in: make(21).dataRepresentation()!) == nil)
    check("empty rejected", ExpensePDFInspection.pages(in: Data()) == nil)
    check("fake PDF header rejected", ExpensePDFInspection.pages(in: Data("%PDF-1.7 broken".utf8)) == nil)
    check("over one MiB rejected", ExpensePDFInspection.pages(in: Data(repeating: 0, count: 1_048_577)) == nil)
    let encrypted = make(1).dataRepresentation(options: [PDFDocumentWriteOption.userPasswordOption: "demo-only", PDFDocumentWriteOption.ownerPasswordOption: "demo-owner"])!
    check("encrypted rejected", ExpensePDFInspection.pages(in: encrypted) == nil)
    try make(2).dataRepresentation()!.write(to: URL(fileURLWithPath: "/private/tmp/evortak-dev049-valid.pdf"))
    let result: [String: Any] = ["platform": "macOS Apple PDFKit; shared iOS parser source", "checks": passed.count, "passed": passed, "realIOSGestures": "manual pending"]
    let json = try JSONSerialization.data(withJSONObject: result, options: [.prettyPrinted, .sortedKeys])
    try json.write(to: URL(fileURLWithPath: "docs/dogrulama/DEV-049-pdf-parser-sonuclar.json"))
  }
}
