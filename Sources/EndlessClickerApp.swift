import SwiftUI

@main
struct EndlessClickerApp: App {
    @StateObject private var state = GameState()

    var body: some Scene {
        WindowGroup {
            ContentView(state: state)
        }
    }
}