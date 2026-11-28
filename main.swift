import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    var timer: Timer?

    func applicationDidFinishLaunching(_ n: Notification) {
        show(" … | …")
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Выход", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        item.menu = menu
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in self?.refresh() }
    }

    // Токен Claude Code из Keychain (читаем через /usr/bin/security, чтобы не было запросов доступа)
    func readToken() -> String? {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/security")
        p.arguments = ["find-generic-password", "-s", "Claude Code-credentials", "-w"]
        let pipe = Pipe(); p.standardOutput = pipe; p.standardError = Pipe()
        guard (try? p.run()) != nil else { return nil }
        p.waitUntilExit()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let oauth = json["claudeAiOauth"] as? [String: Any],
              let token = oauth["accessToken"] as? String else { return nil }
        return token
    }

    func refresh() {
        DispatchQueue.global().async {
            guard let token = self.readToken() else { return self.show(" ? | ?") }
            var req = URLRequest(url: URL(string: "https://api.anthropic.com/api/oauth/usage")!)
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            req.setValue("oauth-2025-04-20", forHTTPHeaderField: "anthropic-beta")
            req.timeoutInterval = 15
            URLSession.shared.dataTask(with: req) { data, _, _ in
                guard let data,
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let five = (json["five_hour"] as? [String: Any])?["utilization"] as? Double,
                      let week = (json["seven_day"] as? [String: Any])?["utilization"] as? Double
                else { return self.show(" ? | ?") }
                self.show(" \(Int(five.rounded())) | \(Int(week.rounded()))")
            }.resume()
        }
    }

    // Оригинальный значок Claude (TrayIconTemplate из Claude.app, лежит в Resources бандла)
    static func claudeIcon() -> NSImage {
        guard let img = Bundle.main.image(forResource: "TrayIconTemplate") else { return sparkIcon() }
        img.size = NSSize(width: 22, height: 22)
        img.isTemplate = true
        return img
    }

    // Запасной вариант: звёздочка-«искра» в стиле Claude, рисуется кодом, монохромная (template) — сама подстраивается под тему
    static func sparkIcon() -> NSImage {
        let size: CGFloat = 16
        let img = NSImage(size: NSSize(width: size, height: size), flipped: false) { r in
            let c = NSPoint(x: r.midX, y: r.midY)
            let path = NSBezierPath()
            let rays = 12
            for i in 0..<rays {
                let a = CGFloat(i) / CGFloat(rays) * 2 * .pi + .pi / 2
                let len: CGFloat = (i % 2 == 0) ? 7.5 : 6.0
                path.move(to: NSPoint(x: c.x + cos(a) * 1.5, y: c.y + sin(a) * 1.5))
                path.line(to: NSPoint(x: c.x + cos(a) * len, y: c.y + sin(a) * len))
            }
            path.lineWidth = 1.8
            path.lineCapStyle = .round
            NSColor.black.setStroke()
            path.stroke()
            return true
        }
        img.isTemplate = true
        return img
    }

    // Всё содержимое (значок + текст + тонкая обводка) рисуется в одну template-картинку,
    // поэтому оно целиком подстраивается под светлую/тёмную тему менюбара
    lazy var icon = AppDelegate.claudeIcon()

    func show(_ s: String) {
        DispatchQueue.main.async {
            let text = s.trimmingCharacters(in: .whitespaces)
            let font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium)
            let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.black]
            let tSize = (text as NSString).size(withAttributes: attrs)
            let h: CGFloat = 18, iconSide: CGFloat = 18, padL: CGFloat = 2, padR: CGFloat = 6, gap: CGFloat = 1
            let w = ceil(padL + iconSide + gap + tSize.width + padR)
            let img = NSImage(size: NSSize(width: w, height: h), flipped: false) { r in
                let border = NSBezierPath(roundedRect: r.insetBy(dx: 0.5, dy: 0.5), xRadius: 5, yRadius: 5)
                border.lineWidth = 1
                NSColor.black.setStroke()
                border.stroke()
                self.icon.draw(in: NSRect(x: padL, y: (h - iconSide) / 2, width: iconSide, height: iconSide))
                (text as NSString).draw(at: NSPoint(x: padL + iconSide + gap, y: (h - tSize.height) / 2), withAttributes: attrs)
                return true
            }
            img.isTemplate = true
            self.item.button?.title = ""
            self.item.button?.image = img
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
