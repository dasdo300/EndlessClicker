import Foundation
import SwiftUI

// MARK: - Save data

private struct SaveData: Codable {
    var coins: Double
    var totalCoinsEarned: Double
    var totalClicks: Int
    var prestige: Int
    var levels: [String: Int]
}

// MARK: - Upgrade definitions

struct UpgradeDef: Identifiable {
    enum Kind: String, Codable {
        case click
        case auto
    }

    let id: String
    let title: String
    let note: String
    let image: String
    let kind: Kind
    let value: Double
    let baseCost: Double
    let emoji: String
}

// MARK: - Floating tap text

struct TapText: Identifiable {
    let id = UUID()
    let value: String
    var offset: CGFloat = 0
    var opacity: Double = 1
}

// MARK: - Game state

@MainActor
final class GameState: ObservableObject {
    @Published var coins: Double = 0
    @Published var totalCoinsEarned: Double = 0
    @Published var totalClicks: Int = 0
    @Published var prestige: Int = 0
    @Published var levels: [String: Int] = [:]
    @Published var tapTexts: [TapText] = []

    let upgrades: [UpgradeDef] = [
        UpgradeDef(id: "cursor", title: "Курсор", note: "+1 за клик", image: "cursor", kind: .click, value: 1, baseCost: 15, emoji: "🖱️"),
        UpgradeDef(id: "factory", title: "Фабрика", note: "+5 за клик", image: "factory", kind: .click, value: 5, baseCost: 120, emoji: "🏭"),
        UpgradeDef(id: "farm", title: "Ферма", note: "+1/сек", image: "farm", kind: .auto, value: 1, baseCost: 35, emoji: "🌾"),
        UpgradeDef(id: "mine", title: "Шахта", note: "+5/сек", image: "mine", kind: .auto, value: 5, baseCost: 250, emoji: "⛏️"),
        UpgradeDef(id: "lab", title: "Лаборатория", note: "+25/сек", image: "lab", kind: .auto, value: 25, baseCost: 1500, emoji: "🧪"),
        UpgradeDef(id: "mint", title: "Монетный двор", note: "+120/сек", image: "coin", kind: .auto, value: 120, baseCost: 8000, emoji: "🪙")
    ]

    var multiplier: Double { Double(prestige) + 1 }

    var clickPower: Double {
        let base = upgrades.filter { $0.kind == .click }.reduce(0) { $0 + Double(level($1.id)) * $1.value }
        return base * multiplier
    }

    var perSecond: Double {
        let base = upgrades.filter { $0.kind == .auto }.reduce(0) { $0 + Double(level($1.id)) * $1.value }
        return base * multiplier
    }

    func level(_ id: String) -> Int { levels[id] ?? 0 }

    func price(of u: UpgradeDef) -> Double {
        let lvl = level(u.id)
        return u.baseCost * pow(1.15, Double(lvl))
    }

    func canBuy(_ u: UpgradeDef) -> Bool { coins >= price(of: u) }

    func buy(_ u: UpgradeDef) {
        let p = price(of: u)
        guard coins >= p else { return }
        coins -= p
        levels[u.id] = level(u.id) + 1
        objectWillChange.send()
        save()
    }

    func tap() {
        coins += clickPower
        totalCoinsEarned += clickPower
        totalClicks += 1
        let text = TapText(value: "+\(fmt(clickPower))")
        tapTexts.append(text)
        withAnimation(.easeOut(duration: 1.1)) {
            if let i = tapTexts.firstIndex(where: { $0.id == text.id }) {
                tapTexts[i].offset = -90
                tapTexts[i].opacity = 0
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            self.tapTexts.removeAll { $0.id == text.id }
        }
        save()
    }

    func prestigeCost() -> Double { 1_000_000 * (Double(prestige) + 1) }

    func canPrestige() -> Bool { coins >= prestigeCost() }

    func doPrestige() {
        guard canPrestige() else { return }
        prestige += 1
        coins = 0
        levels = [:]
        tapTexts = []
        save()
    }

    func tick() {
        coins += perSecond
        totalCoinsEarned += perSecond
    }

    // MARK: - Persistence

    private let saveKey = "com.gaylauncher.endlessclicker.save.v1"

    func save() {
        let s = SaveData(coins: coins, totalCoinsEarned: totalCoinsEarned, totalClicks: totalClicks, prestige: prestige, levels: levels)
        guard let data = try? JSONEncoder().encode(s) else { return }
        UserDefaults.standard.set(data, forKey: saveKey)
    }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: saveKey),
              let s = try? JSONDecoder().decode(SaveData.self, from: data) else { return }
        coins = s.coins
        totalCoinsEarned = s.totalCoinsEarned
        totalClicks = s.totalClicks
        prestige = s.prestige
        levels = s.levels
    }

    func reset() {
        coins = 0
        totalCoinsEarned = 0
        totalClicks = 0
        prestige = 0
        levels = [:]
        tapTexts = []
        UserDefaults.standard.removeObject(forKey: saveKey)
    }
}

// MARK: - Number formatting

func fmt(_ v: Double) -> String {
    if v < 1000 { return String(format: "%.0f", v) }
    let units = ["K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "Ud", "Dd", "Td"]
    var n = v
    var i = 0
    while n >= 1000, i < units.count {
        n /= 1000
        i += 1
    }
    if i == 0 { return String(format: "%.0f", v) }
    return String(format: "%.1f%@", n, units[i - 1])
}