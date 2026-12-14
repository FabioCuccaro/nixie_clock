import ScreenSaver
import WebKit

// macOS screensaver bundle: shows the shared web face in a WKWebView.
// The page and its script are inlined and loaded as a string: the screensaver sandbox
// does not reliably let WebKit read files from the bundle.
// Options: `defaults -currentHost write com.wordclock.saver query "lang=it&theme=ice"`
@objc(WordClockView)
final class WordClockView: ScreenSaverView, WKNavigationDelegate {
    private var web: WKWebView?
    private let note = NSTextField(labelWithString: "")

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        setup()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        animationTimeInterval = 1.0
        wantsLayer = true
        layer?.backgroundColor = NSColor(calibratedRed: 0.106, green: 0.106, blue: 0.102, alpha: 1).cgColor

        // Visible diagnostics: if something fails the screen says what, instead of staying black.
        note.textColor = .white
        note.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        note.maximumNumberOfLines = 0
        note.frame = bounds.insetBy(dx: 24, dy: 24)
        note.autoresizingMask = [.width, .height]
        note.stringValue = "word clock: loading…"
        addSubview(note)

        let w = WKWebView(frame: bounds, configuration: WKWebViewConfiguration())
        w.autoresizingMask = [.width, .height]
        w.navigationDelegate = self
        addSubview(w)
        web = w

        let res = Bundle(for: WordClockView.self).resourceURL
        guard let root = res,
              var html = try? String(contentsOf: root.appendingPathComponent("web/index.html"), encoding: .utf8),
              let js = try? String(contentsOf: root.appendingPathComponent("core/wordclock.js"), encoding: .utf8)
        else { note.stringValue = "word clock: resources not found in the bundle"; return }

        let stored = ScreenSaverDefaults(forModuleWithName: "com.wordclock.saver")?.string(forKey: "query") ?? ""
        let query = "saver=1" + (stored.isEmpty ? "" : "&" + stored)
        html = html.replacingOccurrences(of: "<script src=\"../core/wordclock.js\"></script>", with: "<script>\(js)</script>")
        // The page reads its options from location.search; give it a real URL to read them from.
        html = html.replacingOccurrences(of: "location.search", with: "\"?\(query)\"")
        w.loadHTMLString(html, baseURL: URL(string: "https://wordclock.local/"))
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { note.isHidden = true }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        note.stringValue = "word clock: \(error.localizedDescription)"
    }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        note.stringValue = "word clock: \(error.localizedDescription)"
    }
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        note.stringValue = "word clock: web content process ended"
    }

    override var hasConfigureSheet: Bool { false }
    override func animateOneFrame() {}   // the page redraws itself every minute
}
