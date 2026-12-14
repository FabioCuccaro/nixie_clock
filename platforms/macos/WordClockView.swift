import ScreenSaver
import WebKit

// macOS screensaver bundle: shows the shared web face (Resources/web + Resources/core) in a WKWebView.
// Options: `defaults -currentHost write com.wordclock.saver query "lang=it&theme=ice"`
@objc(WordClockView)
final class WordClockView: ScreenSaverView {
    private var web: WKWebView?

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
        layer?.backgroundColor = NSColor.black.cgColor

        let w = WKWebView(frame: bounds, configuration: WKWebViewConfiguration())
        w.autoresizingMask = [.width, .height]
        w.setValue(false, forKey: "drawsBackground")
        addSubview(w)
        web = w

        let bundle = Bundle(for: WordClockView.self)
        guard let root = bundle.resourceURL else { return }
        let stored = ScreenSaverDefaults(forModuleWithName: "com.wordclock.saver")?.string(forKey: "query") ?? ""
        var comps = URLComponents(url: root.appendingPathComponent("web/index.html"), resolvingAgainstBaseURL: false)!
        comps.query = "saver=1" + (stored.isEmpty ? "" : "&" + stored)
        if let url = comps.url { w.loadFileURL(url, allowingReadAccessTo: root) }
    }

    override var hasConfigureSheet: Bool { false }
    override func animateOneFrame() {}   // the page redraws itself every minute
}
