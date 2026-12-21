import SwiftUI

struct ClickerView: View {
    @ObservedObject var state: GameState

    var body: some View {
        ZStack {
            Color.black.opacity(0.06).ignoresSafeArea()

            VStack(spacing: 24) {
                header

                Spacer()

                tapTarget

                Spacer()

                incomeBar
            }
            .padding()
        }
        .navigationTitle("Кликер")
        .sensoryFeedback(.impact(.light), trigger: state.tapTexts.count)
    }

    // MARK: - header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Баланс")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(fmt(state.coins))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                    .animation(.snappy, value: state.coins)
            }
            Spacer()
            Image(systemName: "sparkles")
                .font(.title2)
                .foregroundStyle(.orange)
        }
    }

    // MARK: - tap target

    private var tapTarget: some View {
        ZStack {
            ForEach(state.tapTexts) { t in
                Text(t.value)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(.orange)
                    .offset(y: t.offset)
                    .opacity(t.opacity)
            }

            Image("cookie")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 300, height: 300)
                .contentShape(Circle())
                .scaleEffect(state.tapTexts.isEmpty ? 1 : 0.92)
                .animation(.interactiveSpring(duration: 0.18), value: state.tapTexts.isEmpty)
                .onTapGesture { state.tap() }
                .accessibilityLabel("Нажми, чтобы заработать \(fmt(state.clickPower))")
        }
    }

    // MARK: - income bar

    private var incomeBar: some View {
        HStack(spacing: 16) {
            statChip(icon: "hand.tap.fill", value: fmt(state.clickPower), label: "за клик")
            statChip(icon: "arrow.trianglehead.clockwise", value: fmt(state.perSecond), label: "в секунду")
            statChip(icon: "chart.line.uptrend.xyaxis", value: fmt(state.totalCoinsEarned), label: "всего")
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func statChip(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .contentTransition(.numericText())
            Text(label)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
    }
}

// MARK: - Shop

struct ShopView: View {
    @ObservedObject var state: GameState

    var body: some View {
        List {
            Section {
                PrestigeRow(state: state)
            } header: {
                Text("Престиж")
            } footer: {
                Text("Сбрасывает прогресс, но навсегда умножает весь доход на \(state.prestige + 2). Требует \(fmt(state.prestigeCost())) монет.")
            }

            Section {
                ForEach(state.upgrades) { u in
                    UpgradeRow(state: state, upgrade: u)
                }
            } header: {
                Text("Апгрейды")
            }
        }
        .navigationTitle("Магазин")
        .listStyle(.insetGrouped)
    }
}

struct UpgradeRow: View {
    @ObservedObject var state: GameState
    let upgrade: UpgradeDef

    var body: some View {
        HStack(spacing: 12) {
            Image(upgrade.image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(upgrade.title)
                    .font(.subheadline.weight(.semibold))
                Text("\(upgrade.emoji) \(upgrade.note) · Ур. \(state.level(upgrade.id))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(fmt(state.price(of: upgrade)))
                    .font(.caption.weight(.semibold))
                    .contentTransition(.numericText())
                Button("Купить") { state.buy(upgrade) }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.mini)
                    .tint(canAfford ? .orange : .gray)
                    .disabled(!canAfford)
            }
        }
        .padding(.vertical, 4)
    }

    private var canAfford: Bool { state.canBuy(upgrade) }
}

struct PrestigeRow: View {
    @ObservedObject var state: GameState

    var body: some View {
        HStack(spacing: 12) {
            Image("prestige")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text("Сияние")
                    .font(.subheadline.weight(.semibold))
                Text("×\(state.prestige + 1) сейчас → ×\(state.prestige + 2)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("Сброс") { state.doPrestige() }
                .buttonStyle(.borderedProminent)
                .controlSize(.mini)
                .tint(.purple)
                .disabled(!state.canPrestige())
        }
    }
}

// MARK: - Stats

struct StatsView: View {
    @ObservedObject var state: GameState

    var body: some View {
        List {
            Section("Прогресс") {
                row("Монеты сейчас", fmt(state.coins))
                row("Заработано всего", fmt(state.totalCoinsEarned))
                row("Кликов", "\(state.totalClicks)")
                row("Престиж", "\(state.prestige)")
            }
            Section("Доход") {
                row("Сила клика", fmt(state.clickPower))
                row("Пассивный доход", fmt(state.perSecond) + "/сек")
            }
            Section("Апгрейды") {
                let owned = state.upgrades.reduce(0) { $0 + state.level($1.id) }
                row("Куплено всего", "\(owned)")
                ForEach(state.upgrades) { u in
                    if state.level(u.id) > 0 {
                        row(u.title, "Ур. \(state.level(u.id))")
                    }
                }
            }
            Section {
                Button(role: .destructive) {
                    showingReset = true
                } label: {
                    Label("Сбросить игру", systemImage: "trash")
                }
            }
        }
        .navigationTitle("Статистика")
        .alert("Сбросить игру?", isPresented: $showingReset) {
            Button("Отмена", role: .cancel) {}
            Button("Сбросить", role: .destructive) { state.reset() }
        } message: {
            Text("Весь прогресс будет удалён без возможности восстановления.")
        }
    }

    @State private var showingReset = false

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Root

struct ContentView: View {
    @ObservedObject var state: GameState

    var body: some View {
        TabView {
            NavigationStack { ClickerView(state: state) }
                .tabItem {
                    Label("Кликер", systemImage: "hand.point.up")
                }

            NavigationStack { ShopView(state: state) }
                .tabItem {
                    Label("Магазин", systemImage: "cart.fill")
                }

            NavigationStack { StatsView(state: state) }
                .tabItem {
                    Label("Статистика", systemImage: "chart.bar.fill")
                }
        }
        .tint(.orange)
        .onAppear { state.load() }
        .onReceive(Timer.publish(every: 1, tolerance: 0.2, on: .main, in: .common).autoconnect()) { _ in
            state.tick()
            state.save()
        }
    }
}