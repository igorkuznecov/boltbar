import Foundation

/// Методы PowerUISmartChargeClient из приватного PowerUI.framework.
/// Через этот же клиент работает «Настройки → Аккумулятор → Лимит заряда» (Manual Charge Limit, MCL).
@objc private protocol SmartChargeClient {
    func isMCLSupported() -> Bool
    func getMCLLimitWithError(_ error: NSErrorPointer) -> UInt8
    func setMCLLimit(_ limit: UInt8, error: NSErrorPointer) -> Bool
}

/// Системный лимит заряда при работе от сети. Его хранит сама macOS,
/// поэтому он действует и после выхода из приложения и виден в Настройках.
final class SystemChargeLimit {
    static let limited: UInt8 = 80
    static let unlimited: UInt8 = 100

    private let client: SmartChargeClient

    /// nil, если на этом Mac или этой версии macOS системного лимита нет.
    init?() {
        let initSelector = NSSelectorFromString("initWithClientName:")
        let required = [
            initSelector,
            #selector(SmartChargeClient.isMCLSupported),
            #selector(SmartChargeClient.getMCLLimitWithError(_:)),
            #selector(SmartChargeClient.setMCLLimit(_:error:)),
        ]
        guard dlopen("/System/Library/PrivateFrameworks/PowerUI.framework/PowerUI", RTLD_NOW) != nil,
              let cls = NSClassFromString("PowerUISmartChargeClient") as? NSObject.Type,
              required.allSatisfy({ cls.instancesRespond(to: $0) }),
              // Клиент живёт всё время работы приложения, так что лишний retain от performSelector не важен
              let allocated = (cls as AnyObject).perform(NSSelectorFromString("alloc"))?.takeUnretainedValue(),
              let object = allocated.perform(initSelector, with: "BoltBar")?.takeUnretainedValue()
        else { return nil }

        client = unsafeBitCast(object, to: SmartChargeClient.self)
        guard client.isMCLSupported() else { return nil }
    }

    /// Текущий лимит в процентах; 100 — лимита нет.
    func currentLimit() throws -> UInt8 {
        var error: NSError?
        let value = client.getMCLLimitWithError(&error)
        if let error { throw error }
        return value
    }

    func setLimit(_ percent: UInt8) throws {
        var error: NSError?
        guard client.setMCLLimit(percent, error: &error) else {
            throw error ?? CocoaError(.featureUnsupported)
        }
    }
}
