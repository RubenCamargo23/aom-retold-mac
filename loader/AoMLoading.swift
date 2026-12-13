// Pantalla de carga para AoMRetold.app
//
// Se abre al lanzar el wrapper (desde "CLI Custom Commands"), muestra en qué etapa va el arranque
// leyendo los logs de Steam y se cierra sola cuando aparece la ventana del juego.
// Debe vivir en <wrapper>.app/Contents/Resources/AoMLoading.app
//
// Compilar: swiftc -O -o AoMLoading AoMLoading.swift   (ver scripts/07-pantalla-de-carga.sh)

import AppKit
import CoreGraphics

let timeoutSeconds: TimeInterval = 8 * 60

final class Loader: NSObject, NSApplicationDelegate {
    var window: NSPanel!
    var title: NSTextField!
    var status: NSTextField!
    var detail: NSTextField!
    var spinner: NSProgressIndicator!
    var closeButton: NSButton!
    var timer: Timer?

    let start = Date()
    let startStamp: String
    let wrapper: URL
    let logs: URL
    var stage = 0
    var sawLauncher = false
    var sawGame = false
    var watching = false      // el juego ya se ve: la ventana se oculta y se vigila su cierre
    var gameGoneSince: Date?
    var shuttingDown = false

    override init() {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "[yyyy-MM-dd HH:mm:ss]"
        startStamp = f.string(from: Date().addingTimeInterval(-5))
        // .../X.app/Contents/Resources/AoMLoading.app -> .../X.app
        wrapper = Bundle.main.bundleURL.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        logs = wrapper.appendingPathComponent("Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/logs")
    }

    func applicationDidFinishLaunching(_ n: Notification) {
        let w: CGFloat = 440, h: CGFloat = 190
        window = NSPanel(contentRect: NSRect(x: 0, y: 0, width: w, height: h),
                         styleMask: [.titled, .fullSizeContentView, .nonactivatingPanel],
                         backing: .buffered, defer: false)
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = true
        window.level = .floating
        window.center()

        let bg = NSVisualEffectView(frame: NSRect(x: 0, y: 0, width: w, height: h))
        bg.material = .hudWindow
        bg.state = .active
        window.contentView = bg

        title = label("Age of Mythology: Retold", size: 20, weight: .bold, y: 130, w: w)
        status = label("Iniciando Wine y Steam…", size: 14, weight: .medium, y: 92, w: w)
        detail = label("", size: 11, weight: .regular, y: 22, w: w)
        detail.textColor = .secondaryLabelColor

        spinner = NSProgressIndicator(frame: NSRect(x: 40, y: 62, width: w - 80, height: 16))
        spinner.style = .bar
        spinner.isIndeterminate = false
        spinner.minValue = 0
        spinner.maxValue = 4
        spinner.doubleValue = 0.3

        closeButton = NSButton(title: "Cerrar", target: self, action: #selector(quit))
        closeButton.frame = NSRect(x: w / 2 - 50, y: 14, width: 100, height: 28)
        closeButton.isHidden = true

        [title, status, spinner, detail, closeButton].forEach { bg.addSubview($0!) }
        window.orderFrontRegardless()

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in self?.tick() }
    }

    func label(_ s: String, size: CGFloat, weight: NSFont.Weight, y: CGFloat, w: CGFloat) -> NSTextField {
        let l = NSTextField(labelWithString: s)
        l.font = .systemFont(ofSize: size, weight: weight)
        l.alignment = .center
        l.frame = NSRect(x: 10, y: y, width: w - 20, height: size + 10)
        return l
    }

    func newLogLines(_ file: String, containing needle: String) -> Bool {
        guard let data = try? String(contentsOf: logs.appendingPathComponent(file), encoding: .utf8) else { return false }
        return data.split(separator: "\n").reversed().prefix(400).contains { line in
            line.contains(needle) && String(line.prefix(21)) >= startStamp
        }
    }

    func running(_ pattern: String) -> Bool {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        p.arguments = ["-f", pattern]
        p.standardOutput = FileHandle.nullDevice
        try? p.run(); p.waitUntilExit()
        return p.terminationStatus == 0
    }

    func gameWindowVisible() -> Bool {
        guard let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] else { return false }
        return list.contains { w in
            guard (w["kCGWindowOwnerName"] as? String ?? "").hasPrefix("AoMRT"),
                  let b = w["kCGWindowBounds"] as? [String: Any],
                  let width = b["Width"] as? Double, let height = b["Height"] as? Double else { return false }
            return width >= 640 && height >= 480
        }
    }

    func set(_ s: Int, _ text: String) {
        if s > stage { stage = s }
        status.stringValue = text
        spinner.doubleValue = max(spinner.doubleValue, Double(s) + 0.3)
    }

    func tick() {
        let elapsed = Int(Date().timeIntervalSince(start))
        detail.stringValue = String(format: "%d:%02d", elapsed / 60, elapsed % 60) +
            (stage >= 3 ? "  ·  la primera vez puede tardar varios minutos" : "")

        let launcher = running(wrapper.path + "/Contents/MacOS/")
        if launcher { sawLauncher = true }
        if sawLauncher && !launcher { return finish("Se cerró la app.", error: true) }
        // Abierto sin que la app esté arrancando (por ejemplo al salir): no molestar
        if !sawLauncher && elapsed > 20 { NSApp.terminate(nil); return }

        if watching { return watchGame(launcher: launcher) }

        if gameWindowVisible() {
            spinner.doubleValue = 4
            status.stringValue = "¡Listo!"
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { self.window.orderOut(nil) }
            watching = true
            return
        }

        let game = running("AoMRT_s.exe")
        if game { sawGame = true }

        if sawGame && !game {
            return finish("El juego se cerró antes de mostrarse.\nRevisa Contents/SharedSupport/Logs/LastRunWine.log", error: true)
        } else if game || newLogLines("console_log.txt", containing: "Game process added : AppID 1934680") {
            set(3, "Cargando el juego…")
        } else if newLogLines("connection_log.txt", containing: "Logged On") {
            set(2, "Sesión iniciada. Lanzando el juego…")
        } else if running("steam.exe") {
            set(1, "Iniciando Steam e iniciando sesión…")
        }

        if Date().timeIntervalSince(start) > timeoutSeconds {
            finish("Está tardando demasiado.\nSi Steam pide iniciar sesión, quita -silent en Configure.", error: true)
        }
    }

    // Cuando el juego termina, Steam (oculto por -silent) se queda abierto y la app ya no vuelve a
    // arrancar al hacer clic. Por eso, al cerrar el juego se cierra Steam de forma ordenada.
    func watchGame(launcher: Bool) {
        if !launcher { NSApp.terminate(nil); return }
        if running("AoMRT_s.exe") { gameGoneSince = nil; return }
        if gameGoneSince == nil { gameGoneSince = Date() }
        let gone = Date().timeIntervalSince(gameGoneSince!)
        if gone > 15 && !shuttingDown {          // margen para que Steam suba las partidas a la nube
            shuttingDown = true
            wine(["C:\\Program Files (x86)\\Steam\\steam.exe", "-shutdown"])
        }
        if gone > 120 {                          // Steam no respondió: cerrar todo el prefix
            wineserver(["-k"])
            NSApp.terminate(nil)
        }
    }

    var support: URL { wrapper.appendingPathComponent("Contents/SharedSupport") }

    func run(_ exe: URL, _ args: [String]) {
        let p = Process()
        p.executableURL = exe
        p.arguments = args
        var env = ProcessInfo.processInfo.environment
        env["WINEPREFIX"] = support.appendingPathComponent("prefix").path
        env["WINEDEBUG"] = "-all"
        p.environment = env
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        try? p.run()
    }
    func wine(_ args: [String]) { run(support.appendingPathComponent("wine/bin/wine"), args) }
    func wineserver(_ args: [String]) { run(support.appendingPathComponent("wine/bin/wineserver"), args) }

    func finish(_ text: String, error: Bool) {
        timer?.invalidate()
        status.stringValue = text
        status.frame.origin.y = 60
        status.frame.size.height = 44
        spinner.isHidden = true
        detail.isHidden = true
        closeButton.isHidden = false
        if error { NSSound.beep() }
    }

    @objc func quit() {
        // Si se cierra tras un error, cerrar también Steam para que el próximo intento arranque limpio
        if !running("AoMRT_s.exe") { wine(["C:\\Program Files (x86)\\Steam\\steam.exe", "-shutdown"]) }
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = Loader()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
