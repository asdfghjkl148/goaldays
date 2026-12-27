import SwiftUI

// MARK: - 液态玻璃背景（柔和渐变 + 彩色光斑，让毛玻璃有东西可透）

struct GlassBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            if scheme == .dark {
                LinearGradient(colors: [Color(red: 0.06, green: 0.08, blue: 0.16), Color(red: 0.03, green: 0.04, blue: 0.09)],
                               startPoint: .top, endPoint: .bottom)
                Circle().fill(Color(red: 0.20, green: 0.42, blue: 1.0).opacity(0.45)).frame(width: 340, height: 340).blur(radius: 90).offset(x: 140, y: -280)
                Circle().fill(Color(red: 0.50, green: 0.35, blue: 1.0).opacity(0.35)).frame(width: 320, height: 320).blur(radius: 95).offset(x: -150, y: 200)
                Circle().fill(Color(red: 0.20, green: 0.75, blue: 0.95).opacity(0.28)).frame(width: 280, height: 280).blur(radius: 90).offset(x: 120, y: 430)
            } else {
                LinearGradient(colors: [Color(red: 0.87, green: 0.93, blue: 1.0), Color(red: 0.96, green: 0.96, blue: 1.0), Color(red: 0.89, green: 0.92, blue: 1.0)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle().fill(Color(red: 0.38, green: 0.64, blue: 1.0).opacity(0.50)).frame(width: 340, height: 340).blur(radius: 80).offset(x: 140, y: -270)
                Circle().fill(Color(red: 0.62, green: 0.50, blue: 1.0).opacity(0.36)).frame(width: 320, height: 320).blur(radius: 90).offset(x: -150, y: 210)
                Circle().fill(Color(red: 0.30, green: 0.82, blue: 0.95).opacity(0.34)).frame(width: 280, height: 280).blur(radius: 80).offset(x: 120, y: 430)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

// MARK: - 毛玻璃卡片

struct GlassCardBackground: View {
    @Environment(\.colorScheme) private var scheme
    var cornerRadius: CGFloat = 24

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        ZStack {
            shape.fill(.ultraThinMaterial)
            shape.fill(
                LinearGradient(colors: [
                    Color.white.opacity(scheme == .dark ? 0.16 : 0.58),
                    Color.white.opacity(scheme == .dark ? 0.04 : 0.12)
                ], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            shape.strokeBorder(
                LinearGradient(colors: [
                    Color.white.opacity(scheme == .dark ? 0.50 : 0.95),
                    Color.white.opacity(scheme == .dark ? 0.08 : 0.20)
                ], startPoint: .topLeading, endPoint: .bottomTrailing),
                lineWidth: 1
            )
        }
        .compositingGroup()
        .shadow(color: Color.black.opacity(scheme == .dark ? 0.40 : 0.10), radius: 18, x: 0, y: 10)
    }
}

extension View {
    /// 液态玻璃卡片
    func glassCard(cornerRadius: CGFloat = 24) -> some View {
        self.background(GlassCardBackground(cornerRadius: cornerRadius))
    }
}

// MARK: - 主按钮：蓝色玻璃胶囊

struct GlassPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(LinearGradient(colors: isEnabled
                                             ? [Color(red: 0.20, green: 0.52, blue: 1.0), Color(red: 0.28, green: 0.70, blue: 1.0)]
                                             : [Color.gray.opacity(0.55), Color.gray.opacity(0.45)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                    // 顶部高光
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(LinearGradient(colors: [Color.white.opacity(0.45), Color.white.opacity(0.0)],
                                             startPoint: .top, endPoint: .center))
                        .padding(1)
                        .blendMode(.softLight)
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(LinearGradient(colors: [Color.white.opacity(0.75), Color.white.opacity(0.10)],
                                                     startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                }
            }
            .shadow(color: isEnabled ? Color(red: 0.20, green: 0.50, blue: 1.0).opacity(0.45) : .clear, radius: 14, x: 0, y: 8)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - 底部液态玻璃导航栏（目标 / 里程碑）

enum MainTab: String, CaseIterable {
    case goals
    case milestones
}

struct GlassTabBar: View {
    @Binding var selected: MainTab
    var milestoneCount: Int
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        HStack(spacing: 6) {
            tabButton(.goals, title: "目标", icon: "target", badge: 0)
            tabButton(.milestones, title: "里程碑", icon: "trophy.fill", badge: milestoneCount)
        }
        .padding(6)
        .background {
            let cap = Capsule(style: .continuous)
            ZStack {
                cap.fill(.ultraThinMaterial)
                cap.fill(LinearGradient(colors: [Color.white.opacity(scheme == .dark ? 0.16 : 0.55),
                                                 Color.white.opacity(scheme == .dark ? 0.04 : 0.12)],
                                        startPoint: .topLeading, endPoint: .bottomTrailing))
                cap.strokeBorder(LinearGradient(colors: [Color.white.opacity(scheme == .dark ? 0.50 : 0.95),
                                                          Color.white.opacity(0.15)],
                                                startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            }
            .compositingGroup()
            .shadow(color: Color.black.opacity(scheme == .dark ? 0.45 : 0.16), radius: 22, x: 0, y: 10)
        }
        .padding(.horizontal, 44)
    }

    private func tabButton(_ tab: MainTab, title: String, icon: String, badge: Int) -> some View {
        let active = selected == tab
        return Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                selected = tab
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                if badge > 0 {
                    Text("\(badge)")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.orange, in: Capsule())
                }
            }
            .foregroundStyle(active ? Color(red: 0.12, green: 0.42, blue: 1.0) : Color.primary.opacity(0.72))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background {
                if active {
                    Capsule(style: .continuous)
                        .fill(Color.white.opacity(scheme == .dark ? 0.18 : 0.72))
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(Color.white.opacity(scheme == .dark ? 0.35 : 0.90), lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(scheme == .dark ? 0.30 : 0.08), radius: 8, x: 0, y: 3)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 根视图：背景 + 内容 + 悬浮导航栏

struct RootView: View {
    @EnvironmentObject var store: GoalStore
    @State private var tab: MainTab = .goals

    var body: some View {
        ZStack(alignment: .bottom) {
            GlassBackground()

            Group {
                switch tab {
                case .goals:
                    ContentView()
                case .milestones:
                    MilestonesView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            GlassTabBar(selected: $tab, milestoneCount: store.milestones.count)
                .padding(.bottom, 4)
        }
    }
}
