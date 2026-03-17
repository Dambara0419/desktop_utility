import SwiftUI

@main
struct DesktopUtilityApp: App {
    @State private var notificationService = NotificationService.shared

    var body: some Scene {
        // メインウィンドウ（デスクトップ配置）
        WindowGroup {
            ContentView()
        }
        .defaultSize(width: 700, height: 500)
        .windowResizability(.contentMinSize)

        // メニューバーアイコン
        MenuBarExtra("DesktopUtility", systemImage: "rectangle.grid.2x2") {
            MenuBarView()
        }
        .menuBarExtraStyle(.window)
    }
}
