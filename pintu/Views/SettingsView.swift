import SwiftUI

/// Settings view
struct SettingsView: View {
    @AppStorage("soundEnabled") private var soundEnabled = true
    @AppStorage("hapticEnabled") private var hapticEnabled = true
    @AppStorage("showTimer") private var showTimer = true

    var body: some View {
        ZStack {
            Color(hex: "1a1a2e")
                .ignoresSafeArea()

            List {
                // Sound settings
                Section {
                    Toggle(isOn: $soundEnabled) {
                        Label("音效", systemImage: "speaker.wave.2.fill")
                    }

                    Toggle(isOn: $hapticEnabled) {
                        Label("触感反馈", systemImage: "iphone.radiowaves.left.and.right")
                    }
                } header: {
                    Text("声音与震动")
                        .foregroundColor(.white.opacity(0.7))
                }
                .listRowBackground(Color(hex: "16213e"))

                // Game settings
                Section {
                    Toggle(isOn: $showTimer) {
                        Label("显示计时器", systemImage: "clock")
                    }
                } header: {
                    Text("游戏")
                        .foregroundColor(.white.opacity(0.7))
                }
                .listRowBackground(Color(hex: "16213e"))

                // About
                Section {
                    HStack {
                        Label("版本", systemImage: "info.circle")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.white.opacity(0.5))
                    }
                } header: {
                    Text("关于")
                        .foregroundColor(.white.opacity(0.7))
                }
                .listRowBackground(Color(hex: "16213e"))
            }
            .scrollContentBackground(.hidden)
            .foregroundColor(.white)
            .tint(Color(hex: "e94560"))
        }
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(hex: "16213e"), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
