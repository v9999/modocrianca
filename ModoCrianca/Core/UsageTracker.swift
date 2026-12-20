import Foundation
import Observation

/// Conta o tempo de uso do dia e avisa quando o limite estoura.
///
/// Usa relógio de parede em vez de contar ticks: assim o tempo continua
/// correndo enquanto a criança está dentro de outro app (o timer do iOS é
/// suspenso em segundo plano, o relógio não).
///
/// Limitação: o estouro é detectado quando o app volta ao primeiro plano.
/// Para agir dentro de outros apps seria necessário o framework DeviceActivity
/// (entitlement Family Controls).
@Observable
final class UsageTracker {
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var dayKey: String
    @ObservationIgnored private var lastTick: Date?

    private(set) var usedSeconds: Double = 0
    private(set) var limitSeconds: Double?
    private(set) var isRunning = false

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.dayKey = Self.todayKey()
        self.usedSeconds = defaults.double(forKey: "usage.\(dayKey)")
    }

    var remainingSeconds: Double? {
        guard let limitSeconds else { return nil }
        return max(0, limitSeconds - usedSeconds)
    }

    var isExpired: Bool {
        guard let remainingSeconds else { return false }
        return remainingSeconds <= 0
    }

    var progress: Double {
        guard let limitSeconds, limitSeconds > 0 else { return 0 }
        return min(1, usedSeconds / limitSeconds)
    }

    func configure(limitMinutes: Int) {
        limitSeconds = limitMinutes > 0 ? Double(limitMinutes) * 60 : nil
        rollDayIfNeeded()
    }

    func start() {
        rollDayIfNeeded()
        lastTick = Date()

        guard !isRunning else { return }
        isRunning = true

        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stop() {
        reconcile()
        timer?.invalidate()
        timer = nil
        isRunning = false
        lastTick = nil
        persist()
    }

    func resetToday() {
        usedSeconds = 0
        lastTick = Date()
        persist()
    }

    // MARK: - Interno

    private func tick() {
        rollDayIfNeeded()
        reconcile()
        if Int(usedSeconds) % 15 == 0 { persist() }
    }

    private func reconcile() {
        guard let lastTick else { return }
        let now = Date()
        let delta = now.timeIntervalSince(lastTick)
        if delta > 0 {
            usedSeconds += delta
        }
        self.lastTick = now
    }

    private func rollDayIfNeeded() {
        let today = Self.todayKey()
        guard today != dayKey else { return }
        reconcile()
        persist()
        dayKey = today
        usedSeconds = defaults.double(forKey: "usage.\(dayKey)")
        lastTick = Date()
    }

    private func persist() {
        defaults.set(usedSeconds, forKey: "usage.\(dayKey)")
    }

    static func todayKey(_ date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

func formatDuration(_ seconds: Double) -> String {
    let total = max(0, Int(seconds.rounded()))
    let hours = total / 3600
    let minutes = (total % 3600) / 60
    let secs = total % 60
    if hours > 0 {
        return String(format: "%d:%02d:%02d", hours, minutes, secs)
    }
    return String(format: "%02d:%02d", minutes, secs)
}
