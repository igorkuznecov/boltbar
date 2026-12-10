import AppKit
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private var activeItem: NSMenuItem!
    private var chargeLimitItem: NSMenuItem?
    private var loginItem: NSMenuItem!
    private let chargeLimit = SystemChargeLimit()
    // Любое включение или выключение (в том числе если caffeinate завершился сам)
    // применяет правило лимита заряда и обновляет меню
    private var caffeinate: Process? {
        didSet {
            if wantsChargeLimit { applyChargeLimit() }
            updateUI()
        }
    }

    private var isActive: Bool { caffeinate?.isRunning == true }

    // Галочка «до 80%» — выбор пользователя; само правило действует, только пока Bolt включён
    private var wantsChargeLimit: Bool {
        get { UserDefaults.standard.bool(forKey: "chargeLimit") }
        set { UserDefaults.standard.set(newValue, forKey: "chargeLimit") }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        let menu = NSMenu()
        activeItem = NSMenuItem(title: localized("Enabled"), action: #selector(toggle), keyEquivalent: "")
        activeItem.target = self
        menu.addItem(activeItem)
        menu.addItem(.separator())
        if chargeLimit != nil {
            let item = NSMenuItem(title: localized("Limit Charge to 80%"), action: #selector(toggleChargeLimit), keyEquivalent: "")
            item.target = self
            item.toolTip = localized("System charge limit on power adapter (System Settings → Battery); applies while Bolt is enabled")
            menu.addItem(item)
            chargeLimitItem = item
        }
        loginItem = NSMenuItem(title: localized("Open at Login"), action: #selector(toggleLoginItem), keyEquivalent: "")
        loginItem.target = self
        menu.addItem(loginItem)
        menu.addItem(.separator())
        let quitItem = NSMenuItem(title: localized("Quit"), action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        menu.delegate = self
        statusItem.menu = menu

        // Первый запуск этой версии: галочку берём из текущего системного лимита
        if UserDefaults.standard.object(forKey: "chargeLimit") == nil, let chargeLimit {
            wantsChargeLimit = (try? chargeLimit.currentLimit()) == SystemChargeLimit.limited
        }
        // Включаемся в том состоянии, в котором Bolt был при выходе
        if UserDefaults.standard.bool(forKey: "active") {
            start()
        } else if wantsChargeLimit {
            applyChargeLimit()
        }
        updateUI()
    }

    @objc private func toggle() {
        isActive ? stop() : start()
        // Запоминаем выбор пользователя (не сам выход, при котором Bolt тоже выключается)
        UserDefaults.standard.set(isActive, forKey: "active")
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    @objc private func toggleChargeLimit() {
        wantsChargeLimit.toggle()
        applyChargeLimit()
        updateUI()
    }

    // 80%, пока Bolt включён и стоит галочка; иначе снимаем лимит, но только свой (80%),
    // чтобы не трогать другое значение, выставленное в Настройках вручную
    private func applyChargeLimit() {
        guard let chargeLimit else { return }
        do {
            if wantsChargeLimit && isActive {
                try chargeLimit.setLimit(SystemChargeLimit.limited)
            } else if try chargeLimit.currentLimit() == SystemChargeLimit.limited {
                try chargeLimit.setLimit(SystemChargeLimit.unlimited)
            }
        } catch {
            NSLog("Charge limit error: \(error)")
            NSSound.beep()
        }
    }

    // Объект входа можно разрешить или запретить в Настройках, поэтому состояние перечитывается при открытии меню
    func menuNeedsUpdate(_ menu: NSMenu) {
        updateUI()
    }

    @objc private func toggleLoginItem() {
        let service = SMAppService.mainApp
        do {
            switch service.status {
            case .enabled: try service.unregister()
            case .requiresApproval: break // уже зарегистрирован, но запрещён в Настройках
            default: try service.register()
            }
        } catch {
            NSLog("Login item error: \(error)")
        }
        // Разрешить запрещённый объект входа может только пользователь — открываем ему этот раздел Настроек
        if service.status == .requiresApproval {
            SMAppService.openSystemSettingsLoginItems()
        }
        updateUI()
    }

    private func start() {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        // -w: caffeinate сам завершится, если приложение умрёт любым способом
        p.arguments = ["-dimsu", "-w", String(ProcessInfo.processInfo.processIdentifier)]
        p.terminationHandler = { [weak self] _ in
            DispatchQueue.main.async { self?.caffeinate = nil }
        }
        do {
            try p.run()
            caffeinate = p
        } catch {
            NSLog("caffeinate error: \(error)")
        }
    }

    private func stop() {
        caffeinate?.terminationHandler = nil
        caffeinate?.terminate()
        caffeinate = nil
    }

    private func updateUI() {
        let active = isActive
        let symbol = active ? "bolt.fill" : "bolt.slash.fill"
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: "Caffeinate")
        image?.isTemplate = true
        statusItem.button?.image = image
        // Шаблонная иконка сама подстраивается под бар (белая на тёмном),
        // appearsDisabled даёт системное «серое» затемнение в выключенном состоянии
        statusItem.button?.appearsDisabled = !active
        show(activeItem, checked: active, gray: !active)
        let loginStatus = SMAppService.mainApp.status
        show(loginItem, checked: loginStatus == .enabled, gray: loginStatus != .enabled)
        if #available(macOS 14.4, *) {
            loginItem.subtitle = loginStatus == .requiresApproval ? localized("Allow in System Settings") : nil
        }
        if let chargeLimitItem {
            // Галочка — выбор пользователя; серый — правило сейчас не действует (Bolt выключен)
            show(chargeLimitItem, checked: wantsChargeLimit, gray: !(wantsChargeLimit && active))
        }
    }

    // Галочка — пункт выбран, серый текст — сейчас не действует
    private func show(_ item: NSMenuItem, checked: Bool, gray: Bool) {
        item.state = checked ? .on : .off
        item.attributedTitle = gray ? NSAttributedString(
            string: item.title,
            attributes: [.font: NSFont.menuFont(ofSize: 0), .foregroundColor: NSColor.secondaryLabelColor]) : nil
    }

    func applicationWillTerminate(_ notification: Notification) {
        stop()
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
