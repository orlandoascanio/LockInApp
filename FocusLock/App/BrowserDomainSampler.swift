import Foundation
import FocusLockCore

/// Reads which website the front browser tab is on: for Insights' focus
/// time, and to offer guarding it from the menu bar.
///
/// Only ever asked about a browser Quietwhile already has permission to read
/// for guarding, so it never puts up a macOS dialog of its own.
final class BrowserDomainSampler {
    private let scripting: BrowserScripting
    private let queue = DispatchQueue(label: "com.lockin.focus-time-sampler")
    private var isSampling = false

    init(scripting: BrowserScripting = AppleScriptBrowserScripting()) {
        self.scripting = scripting
    }

    /// Calls back on the main thread with the host, or `nil` when there is
    /// no page or the browser would not say.
    func host(in browser: SupportedBrowser, completion: @escaping (String?) -> Void) {
        guard !isSampling else { return }
        isSampling = true
        pageURL(in: browser) { url in
            self.isSampling = false
            completion(url?.host)
        }
    }

    /// Calls back on the main thread with the front tab's web address, or
    /// `nil` when it isn't a web page or the browser would not say.
    func pageURL(in browser: SupportedBrowser, completion: @escaping (URL?) -> Void) {
        queue.async { [scripting] in
            var page: URL?
            if case .success(let url) = scripting.currentURL(in: browser), let scheme = url?.scheme, ["http", "https"].contains(scheme) {
                page = url
            }
            DispatchQueue.main.async {
                completion(page)
            }
        }
    }
}
