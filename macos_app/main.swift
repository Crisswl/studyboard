import Cocoa
import WebKit
import UniformTypeIdentifiers

// StudyBoard · contenedor nativo de macOS.
// - Sirve la build web de Flutter desde un servidor local ligado solo a 127.0.0.1.
// - La interfaz se muestra en un WKWebView con almacenamiento web persistente.
// - No hay cuentas, nube, telemetría ni conexiones salientes.

let loopbackHost = "127.0.0.1"
let preferredPort: UInt16 = 47821

func jsStringLiteral(_ value: String) -> String {
    if let data = try? JSONSerialization.data(withJSONObject: [value], options: []),
       let text = String(data: data, encoding: .utf8) {
        return String(text.dropFirst().dropLast())
    }
    return "null"
}

/// Minimal static file server bound to the loopback interface. Flutter web
/// needs HTTP for WASM streaming compilation, workers, and web storage; serving
/// only from 127.0.0.1 keeps the app local and offline.
final class LocalFileServer {
    private let root: URL
    private let rootPrefix: String
    private let queue = DispatchQueue(label: "app.studyboard.http", attributes: .concurrent)
    private var listenFD: Int32 = -1
    private(set) var port: UInt16 = 0

    init(root: URL) {
        let standardized = root.standardizedFileURL
        self.root = standardized
        self.rootPrefix = standardized.path.hasSuffix("/") ? standardized.path : standardized.path + "/"
    }

    deinit {
        stop()
    }

    func start(preferredPorts: [UInt16]) -> UInt16? {
        for candidate in preferredPorts {
            let fd = socket(AF_INET, SOCK_STREAM, 0)
            if fd < 0 { continue }

            var reuse: Int32 = 1
            setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &reuse, socklen_t(MemoryLayout<Int32>.size))

            var address = sockaddr_in()
            address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
            address.sin_family = sa_family_t(AF_INET)
            address.sin_port = candidate.bigEndian
            address.sin_addr = in_addr(s_addr: inet_addr(loopbackHost))

            let bound = withUnsafePointer(to: &address) { pointer in
                pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockaddrPointer in
                    bind(fd, sockaddrPointer, socklen_t(MemoryLayout<sockaddr_in>.size))
                }
            }
            guard bound == 0 else {
                close(fd)
                continue
            }
            guard listen(fd, 64) == 0 else {
                close(fd)
                continue
            }

            listenFD = fd
            port = candidate
            queue.async { [weak self] in self?.acceptLoop(fd: fd) }
            return candidate
        }
        return nil
    }

    func stop() {
        let fd = listenFD
        listenFD = -1
        if fd >= 0 { close(fd) }
    }

    private func acceptLoop(fd: Int32) {
        while true {
            var clientAddress = sockaddr_in()
            var length = socklen_t(MemoryLayout<sockaddr_in>.size)
            let client = withUnsafeMutablePointer(to: &clientAddress) { pointer in
                pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockaddrPointer in
                    accept(fd, sockaddrPointer, &length)
                }
            }
            if client < 0 {
                if errno == EINTR { continue }
                break
            }
            var noSignal: Int32 = 1
            setsockopt(client, SOL_SOCKET, SO_NOSIGPIPE, &noSignal, socklen_t(MemoryLayout<Int32>.size))
            queue.async { [weak self] in self?.handle(client: client) }
        }
    }

    private func handle(client: Int32) {
        defer { close(client) }

        var receiveTimeout = timeval(tv_sec: 10, tv_usec: 0)
        setsockopt(client, SOL_SOCKET, SO_RCVTIMEO, &receiveTimeout, socklen_t(MemoryLayout<timeval>.size))
        var sendTimeout = timeval(tv_sec: 15, tv_usec: 0)
        setsockopt(client, SOL_SOCKET, SO_SNDTIMEO, &sendTimeout, socklen_t(MemoryLayout<timeval>.size))

        var request = Data()
        var buffer = [UInt8](repeating: 0, count: 16_384)
        let separator = Data("\r\n\r\n".utf8)
        while request.count < 65_536 {
            let received = recv(client, &buffer, buffer.count, 0)
            if received <= 0 { break }
            request.append(contentsOf: buffer[0..<received])
            if request.range(of: separator) != nil { break }
        }

        guard let text = String(data: request, encoding: .utf8),
              let firstLine = text.components(separatedBy: "\r\n").first else {
            sendStatus(client, code: "400 Bad Request", body: "Bad Request")
            return
        }
        let parts = firstLine.split(separator: " ")
        guard parts.count >= 2 else {
            sendStatus(client, code: "400 Bad Request", body: "Bad Request")
            return
        }
        let method = String(parts[0]).uppercased()
        guard method == "GET" || method == "HEAD" else {
            sendStatus(client, code: "405 Method Not Allowed", body: "Method Not Allowed")
            return
        }

        // Reject requests whose Host is not this loopback server. This blocks
        // DNS-rebinding attempts from web pages that resolve a public name to
        // 127.0.0.1 while sending a foreign Host header.
        let expectedHost = "\(loopbackHost):\(port)".lowercased()
        guard headerValue("host", in: text)?.lowercased() == expectedHost else {
            sendStatus(client, code: "403 Forbidden", body: "Forbidden")
            return
        }

        guard parts[1].hasPrefix("/") else {
            sendStatus(client, code: "400 Bad Request", body: "Bad Request")
            return
        }
        var target = String(parts[1])
        if let query = target.firstIndex(of: "?") { target = String(target[..<query]) }
        if let fragment = target.firstIndex(of: "#") { target = String(target[..<fragment]) }
        let decoded = target.removingPercentEncoding ?? target
        var relative = decoded
        while relative.hasPrefix("/") { relative.removeFirst() }
        if relative.isEmpty { relative = "index.html" }

        let candidate = root.appendingPathComponent(relative).standardizedFileURL
        let isInsideRoot = candidate.path == root.path || candidate.path.hasPrefix(rootPrefix)
        guard isInsideRoot else {
            sendStatus(client, code: "403 Forbidden", body: "Forbidden")
            return
        }

        var fileURL = candidate
        var isDirectory: ObjCBool = false
        if FileManager.default.fileExists(atPath: fileURL.path, isDirectory: &isDirectory), isDirectory.boolValue {
            fileURL = fileURL.appendingPathComponent("index.html")
        }
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            sendStatus(client, code: "404 Not Found", body: "Not Found")
            return
        }
        guard let data = try? Data(contentsOf: fileURL) else {
            sendStatus(client, code: "500 Internal Server Error", body: "Internal Server Error")
            return
        }

        var header = "HTTP/1.1 200 OK\r\n"
        header += "Content-Type: \(mimeType(for: fileURL.pathExtension.lowercased()))\r\n"
        header += "Content-Length: \(data.count)\r\n"
        header += "Cache-Control: no-cache\r\n"
        header += securityHeaders
        header += "Connection: close\r\n\r\n"
        sendAll(client, Data(header.utf8))
        if method != "HEAD" { sendAll(client, data) }
    }

    private var securityHeaders: String {
        var headers = ""
        headers += "X-Content-Type-Options: nosniff\r\n"
        headers += "Referrer-Policy: no-referrer\r\n"
        headers += "X-Frame-Options: DENY\r\n"
        return headers
    }

    private func headerValue(_ name: String, in request: String) -> String? {
        let wanted = name.lowercased()
        for line in request.components(separatedBy: "\r\n").dropFirst() {
            guard let colon = line.firstIndex(of: ":") else { continue }
            let key = line[..<colon].trimmingCharacters(in: .whitespaces).lowercased()
            if key == wanted {
                return line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            }
        }
        return nil
    }

    private func sendStatus(_ client: Int32, code: String, body: String) {
        let data = Data(body.utf8)
        var header = "HTTP/1.1 \(code)\r\n"
        header += "Content-Type: text/plain; charset=utf-8\r\n"
        header += "Content-Length: \(data.count)\r\n"
        header += securityHeaders
        header += "Connection: close\r\n\r\n"
        sendAll(client, Data(header.utf8))
        sendAll(client, data)
    }

    private func sendAll(_ client: Int32, _ data: Data) {
        data.withUnsafeBytes { raw in
            guard let base = raw.bindMemory(to: UInt8.self).baseAddress else { return }
            var sent = 0
            while sent < data.count {
                let written = send(client, base + sent, data.count - sent, 0)
                if written <= 0 { break }
                sent += written
            }
        }
    }

    private func mimeType(for ext: String) -> String {
        switch ext {
        case "html", "htm": return "text/html; charset=utf-8"
        case "js", "mjs": return "text/javascript; charset=utf-8"
        case "css": return "text/css; charset=utf-8"
        case "json", "map": return "application/json; charset=utf-8"
        case "wasm": return "application/wasm"
        case "png": return "image/png"
        case "jpg", "jpeg": return "image/jpeg"
        case "webp": return "image/webp"
        case "gif": return "image/gif"
        case "svg": return "image/svg+xml"
        case "ico": return "image/x-icon"
        case "ttf": return "font/ttf"
        case "otf": return "font/otf"
        case "woff": return "font/woff"
        case "woff2": return "font/woff2"
        case "txt", "symbols": return "text/plain; charset=utf-8"
        default: return "application/octet-stream"
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate, WKDownloadDelegate {
    var window: NSWindow!
    var webView: WKWebView!
    var server: LocalFileServer?
    var allowedOrigin = ""
    var didRunTest = false

    lazy var testJS: String? = {
        guard let path = ProcessInfo.processInfo.environment["STUDYBOARD_TEST_JS"], !path.isEmpty else { return nil }
        return try? String(contentsOfFile: path, encoding: .utf8)
    }()

    // MARK: - Arranque

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        setupMenu()

        guard let webRoot = Bundle.main.resourceURL?.appendingPathComponent("web", isDirectory: true),
              FileManager.default.fileExists(atPath: webRoot.appendingPathComponent("index.html").path) else {
            log("No se encontró Resources/web/index.html en el paquete")
            NSApp.terminate(nil)
            return
        }

        let fileServer = LocalFileServer(root: webRoot)
        let candidates = (0..<10).map { preferredPort + UInt16($0) }
        guard let port = fileServer.start(preferredPorts: candidates) else {
            log("No se pudo iniciar el servidor local en 127.0.0.1")
            NSApp.terminate(nil)
            return
        }
        server = fileServer
        let origin = "http://\(loopbackHost):\(port)"
        allowedOrigin = origin

        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.preferences.javaScriptCanOpenWindowsAutomatically = false
        config.defaultWebpagePreferences.allowsContentJavaScript = true
        config.mediaTypesRequiringUserActionForPlayback = .all
        if config.preferences.responds(to: Selector(("setDeveloperExtrasEnabled:"))) {
            config.preferences.setValue(false, forKey: "developerExtrasEnabled")
        }

        let controller = WKUserContentController()
        controller.add(self, name: "studyboard")
        let bootstrapJS = """
        window.__STUDYBOARD_NATIVE__ = true;
        function __sbSend(type, message) {
          try { window.webkit.messageHandlers.studyboard.postMessage({ type: type, message: String(message) }); } catch (e) {}
        }
        window.addEventListener('error', function (event) {
          __sbSend('error', (event.message || 'error') + ' @ ' + (event.filename || '') + ':' + (event.lineno || 0));
        });
        window.addEventListener('unhandledrejection', function (event) {
          var reason = event.reason;
          __sbSend('error', 'Unhandled rejection: ' + (reason && reason.stack ? reason.stack : String(reason)));
        });
        (function () {
          var originalError = console.error;
          console.error = function () {
            try { __sbSend('console', Array.prototype.map.call(arguments, String).join(' ')); } catch (e) {}
            return originalError.apply(console, arguments);
          };
        })();
        """
        controller.addUserScript(WKUserScript(source: bootstrapJS, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController = controller

        let rect = NSRect(x: 0, y: 0, width: 1440, height: 920)
        window = NSWindow(contentRect: rect, styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        window.title = "StudyBoard"
        window.minSize = NSSize(width: 960, height: 640)
        window.isReleasedWhenClosed = false
        window.tabbingMode = .disallowed
        window.sharingType = .readOnly
        window.backgroundColor = NSColor(calibratedRed: 3.0 / 255.0, green: 6.0 / 255.0, blue: 23.0 / 255.0, alpha: 1.0)
        window.center()

        let content = window.contentView!
        webView = WKWebView(frame: content.bounds, configuration: config)
        webView.autoresizingMask = [.width, .height]
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsMagnification = false
        content.addSubview(webView)

        guard let url = URL(string: origin + "/") else {
            log("URL local no válida")
            NSApp.terminate(nil)
            return
        }
        webView.load(URLRequest(url: url))
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        window.makeKey()
    }

    func applicationWillTerminate(_ notification: Notification) {
        server?.stop()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        window?.makeKeyAndOrderFront(nil)
        return true
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        if let window = window, !window.isKeyWindow {
            window.makeKeyAndOrderFront(nil)
        }
    }

    // MARK: - Menú

    /// Picks Spanish or English for the native menu bar from the system's
    /// preferred languages; Spanish is the fallback for any other locale.
    private func l(_ es: String, _ en: String) -> String {
        let preferred = Locale.preferredLanguages.first?.lowercased() ?? "es"
        return preferred.hasPrefix("en") ? en : es
    }

    func setupMenu() {
        let main = NSMenu()

        let appItem = NSMenuItem()
        main.addItem(appItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: l("Acerca de StudyBoard", "About StudyBoard"), action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: l("Ocultar StudyBoard", "Hide StudyBoard"), action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
        let hideOthers = NSMenuItem(title: l("Ocultar los demás", "Hide Others"), action: #selector(NSApplication.hideOtherApplications(_:)), keyEquivalent: "h")
        hideOthers.keyEquivalentModifierMask = [.command, .option]
        appMenu.addItem(hideOthers)
        appMenu.addItem(withTitle: l("Mostrar todo", "Show All"), action: #selector(NSApplication.unhideAllApplications(_:)), keyEquivalent: "")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: l("Salir de StudyBoard", "Quit StudyBoard"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu

        let editItem = NSMenuItem()
        main.addItem(editItem)
        let editMenu = NSMenu(title: l("Edición", "Edit"))
        editMenu.addItem(withTitle: l("Deshacer", "Undo"), action: Selector(("undo:")), keyEquivalent: "z")
        let redo = NSMenuItem(title: l("Rehacer", "Redo"), action: Selector(("redo:")), keyEquivalent: "z")
        redo.keyEquivalentModifierMask = [.command, .shift]
        editMenu.addItem(redo)
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: l("Cortar", "Cut"), action: Selector(("cut:")), keyEquivalent: "x")
        editMenu.addItem(withTitle: l("Copiar", "Copy"), action: Selector(("copy:")), keyEquivalent: "c")
        editMenu.addItem(withTitle: l("Pegar", "Paste"), action: Selector(("paste:")), keyEquivalent: "v")
        editMenu.addItem(withTitle: l("Seleccionar todo", "Select All"), action: Selector(("selectAll:")), keyEquivalent: "a")
        editItem.submenu = editMenu

        let windowItem = NSMenuItem()
        main.addItem(windowItem)
        let windowMenu = NSMenu(title: l("Ventana", "Window"))
        windowMenu.addItem(withTitle: l("Minimizar", "Minimize"), action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
        windowMenu.addItem(withTitle: l("Zoom", "Zoom"), action: #selector(NSWindow.performZoom(_:)), keyEquivalent: "")
        windowMenu.addItem(.separator())
        windowMenu.addItem(withTitle: l("Traer todo al frente", "Bring All to Front"), action: #selector(NSApplication.arrangeInFront(_:)), keyEquivalent: "")
        windowItem.submenu = windowMenu
        NSApp.windowsMenu = windowMenu

        NSApp.mainMenu = main
    }

    // MARK: - WKScriptMessageHandler

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "studyboard",
              let body = message.body as? [String: Any],
              let type = body["type"] as? String else { return }
        let text = (body["message"] as? String) ?? ""
        switch type {
        case "error":
            log("JS error: \(text)")
        case "console":
            log("JS console.error: \(text)")
        default:
            break
        }
    }

    // MARK: - Navegación restringida

    private func isAllowed(_ url: URL) -> Bool {
        guard let scheme = url.scheme, let host = url.host, let port = url.port else { return false }
        return "\(scheme)://\(host):\(port)" == allowedOrigin
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.cancel)
            return
        }
        let scheme = url.scheme ?? ""
        let localScheme = scheme == "about" || scheme == "blob" || scheme == "data"
        // Blob/data downloads generated by the web build (.ics, attachments) and
        // files served by the local origin. Remote URLs are never downloaded.
        if navigationAction.shouldPerformDownload {
            decisionHandler(localScheme || isAllowed(url) ? .download : .cancel)
            return
        }
        if let frame = navigationAction.targetFrame, !frame.isMainFrame {
            decisionHandler(localScheme || isAllowed(url) ? .allow : .cancel)
            return
        }
        if localScheme || isAllowed(url) {
            decisionHandler(.allow)
            return
        }
        if scheme == "http" || scheme == "https" {
            NSWorkspace.shared.open(url)
        }
        decisionHandler(.cancel)
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        guard let url = navigationResponse.response.url else {
            decisionHandler(.cancel)
            return
        }
        let scheme = url.scheme ?? ""
        let localScheme = scheme == "about" || scheme == "blob" || scheme == "data"
        guard localScheme || isAllowed(url) else {
            decisionHandler(.cancel)
            return
        }
        if !navigationResponse.canShowMIMEType {
            decisionHandler(.download)
            return
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) {
        download.delegate = self
    }

    func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) {
        download.delegate = self
    }

    func download(_ download: WKDownload, decideDestinationUsing response: URLResponse, suggestedFilename: String, completionHandler: @escaping (URL?) -> Void) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = suggestedFilename
        panel.canCreateDirectories = true
        panel.beginSheetModal(for: window) { result in
            completionHandler(result == .OK ? panel.url : nil)
        }
    }

    func downloadDidFinish(_ download: WKDownload) {
        log("Descarga completada")
    }

    func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {
        log("Error de descarga: \(error.localizedDescription)")
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        nil
    }

    func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping ([URL]?) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = parameters.allowsMultipleSelection
        panel.beginSheetModal(for: window) { response in
            completionHandler(response == .OK ? panel.urls : nil)
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        log("Error de navegación: \(error.localizedDescription)")
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        log("Error al cargar la interfaz: \(error.localizedDescription)")
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        log("El proceso web se detuvo; recargando")
        webView.reload()
    }

    // Arnés de pruebas local (solo se activa con STUDYBOARD_TEST_JS).
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard !didRunTest, let js = testJS else { return }
        didRunTest = true
        let delay = Double(ProcessInfo.processInfo.environment["STUDYBOARD_TEST_DELAY"] ?? "2.5") ?? 2.5
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            webView.callAsyncJavaScript(js, arguments: [:], in: nil, in: .page) { result in
                switch result {
                case .success(let value):
                    self?.log("TEST_RESULT: \(String(describing: value))")
                case .failure(let error):
                    self?.log("TEST_ERROR: \(error.localizedDescription)")
                }
                if ProcessInfo.processInfo.environment["STUDYBOARD_TEST_QUIT"] == "1" {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { NSApp.terminate(nil) }
                }
            }
        }
    }

    func log(_ text: String) {
        fputs("StudyBoard: \(text)\n", stderr)
    }
}

let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.run()
