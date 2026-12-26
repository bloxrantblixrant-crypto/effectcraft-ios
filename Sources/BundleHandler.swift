import Foundation
import WebKit

/// Serves the bundled web build. file:// URLs cannot load WebAssembly properly.
final class BundleHandler: NSObject, WKURLSchemeHandler {
    private let types = [
        "html": "text/html", "js": "text/javascript", "css": "text/css",
        "wasm": "application/wasm", "json": "application/json",
        "svg": "image/svg+xml", "png": "image/png"
    ]

    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url,
              let root = Bundle.main.resourceURL?.appendingPathComponent("Web") else { return }
        var path = String(url.path.drop(while: { $0 == "/" }))
        if path.hasPrefix("effectcraft-mod/") { path.removeFirst("effectcraft-mod/".count) }
        if path.isEmpty { path = "index.html" }

        let file = root.appendingPathComponent(path)
        let data = try? Data(contentsOf: file, options: .mappedIfSafe)
        let response = HTTPURLResponse(
            url: url, statusCode: data == nil ? 404 : 200, httpVersion: "HTTP/1.1",
            headerFields: [
                "Content-Type": types[file.pathExtension] ?? "application/octet-stream",
                "Content-Length": String(data?.count ?? 0)
            ])!
        task.didReceive(response)
        task.didReceive(data ?? Data())
        task.didFinish()
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}
