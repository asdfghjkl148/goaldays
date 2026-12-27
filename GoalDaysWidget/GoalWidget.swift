import WidgetKit
import SwiftUI

struct GoalWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: GoalSnapshotFile?
}

struct GoalProvider: TimelineProvider {
    func placeholder(in context: Context) -> GoalWidgetEntry {
        GoalWidgetEntry(date: Date(), snapshot: Self.sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (GoalWidgetEntry) -> Void) {
        if context.isPreview {
            completion(GoalWidgetEntry(date: Date(), snapshot: Self.sample))
        } else {
            completion(GoalWidgetEntry(date: Date(), snapshot: SharedData.read()))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GoalWidgetEntry>) -> Void) {
        let entry = GoalWidgetEntry(date: Date(), snapshot: SharedData.read())
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    static let sample = GoalSnapshotFile(
        goals: [
            GoalSnapshot(id: UUID(), name: "攒 5000 元", target: 5000, saved: 1170, percent: 23.4,
                         remainingDays: 312, dayNumber: 54, totalDays: 365, isDone: false, todayTotal: 50, updatedAt: Date())
        ],
        updatedAt: Date()
    )
}

// MARK: - 小组件背景

struct WidgetBg: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.08, green: 0.30, blue: 0.92), Color(red: 0.25, green: 0.62, blue: 1.0)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle().fill(Color.white.opacity(0.16)).frame(width: 150, height: 150).blur(radius: 28).offset(x: 70, y: -62)
            Circle().fill(Color(red: 0.60, green: 0.45, blue: 1.0).opacity(0.38)).frame(width: 130, height: 130).blur(radius: 28).offset(x: -72, y: 84)
        }
    }
}

extension View {
    @ViewBuilder func widgetBg() -> some View {
        if #available(iOS 17.0, *) {
            self.containerBackground(for: .widget) { WidgetBg() }
        } else {
            self.background(WidgetBg())
        }
    }
}

// MARK: - 圆环

struct WidgetRing<Content: View>: View {
    let percent: Double
    var size: CGFloat = 60
    var lineWidth: CGFloat = 7
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.26), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(max(0.001, min(1, percent / 100))))
                .stroke(LinearGradient(colors: [Color(red: 0.60, green: 0.95, blue: 1.0), Color.white],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            content()
        }
        .frame(width: size, height: size)
    }
}

// MARK: - 小组件内容

struct GoalWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: GoalWidgetEntry

    private var primary: GoalSnapshot? { entry.snapshot?.goals.first }

    var body: some View {
        switch family {
        case .accessoryCircular:
            circularView
        case .accessoryRectangular:
            rectangularView
        case .systemMedium:
            mediumView.widgetBg()
        default:
            smallView.widgetBg()
        }
    }

    private func ringText(_ g: GoalSnapshot) -> String {
        if g.isDone { return "✓" }
        let p = Int(min(100, g.percent).rounded())
        return "\(p)%"
    }

    private func remainingText(_ g: GoalSnapshot) -> String {
        if g.remainingDays < 0 { return "已过期 \(-g.remainingDays) 天" }
        if g.remainingDays == 0 { return "今天截止" }
        return "还剩 \(g.remainingDays) 天"
    }

    // 小尺寸
    private var smallView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: "target").font(.system(size: 11, weight: .bold))
                Text("小目标").font(.system(size: 11, weight: .semibold))
                Spacer(minLength: 0)
            }
            .foregroundStyle(.white.opacity(0.88))

            if let g = primary {
                Spacer(minLength: 0)
                HStack(spacing: 8) {
                    WidgetRing(percent: g.isDone ? 100 : g.percent, size: 54, lineWidth: 7) {
                        Text(ringText(g))
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                            .minimumScaleFactor(0.5)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(g.name)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(remainingText(g))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.white.opacity(0.88))
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
                Text("\(money(g.saved)) / \(money(g.target))")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.92))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            } else {
                Spacer()
                VStack(spacing: 5) {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 24, weight: .medium))
                    Text("打开小目标\n新建一个目标")
                        .font(.system(size: 12, weight: .semibold))
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(.white.opacity(0.92))
                .frame(maxWidth: .infinity)
                Spacer()
            }
        }
    }

    // 中尺寸
    private var mediumView: some View {
        HStack(spacing: 14) {
            if let g = primary {
                WidgetRing(percent: g.isDone ? 100 : g.percent, size: 78, lineWidth: 9) {
                    Text(ringText(g))
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.5)
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "target").font(.system(size: 11, weight: .bold))
                        Text("小目标").font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(.white.opacity(0.85))
                    Text(g.name)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text("\(money(g.saved)) / \(money(g.target))")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.95))
                        .lineLimit(1)
                    Text("\(remainingText(g)) · 第 \(g.dayNumber)/\(g.totalDays) 天")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            } else {
                VStack(spacing: 6) {
                    Image(systemName: "target").font(.system(size: 28, weight: .medium))
                    Text("打开小目标，定个目标吧")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(.white.opacity(0.92))
                .frame(maxWidth: .infinity)
            }
        }
    }

    // 锁屏圆形
    private var circularView: some View {
        ZStack {
            AccessoryWidgetBackground()
            if let g = primary {
                Circle().stroke(Color.primary.opacity(0.22), lineWidth: 4).padding(3)
                Circle()
                    .trim(from: 0, to: CGFloat(max(0.001, min(1, (g.isDone ? 100 : g.percent) / 100))))
                    .stroke(style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .padding(3)
                Text(ringText(g))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .widgetAccentable()
            } else {
                Image(systemName: "target").font(.system(size: 20, weight: .semibold))
            }
        }
    }

    // 锁屏长方形
    private var rectangularView: some View {
        HStack(spacing: 8) {
            Image(systemName: "target")
                .font(.system(size: 20, weight: .semibold))
                .widgetAccentable()
            if let g = primary {
                VStack(alignment: .leading, spacing: 1) {
                    Text(g.name)
                        .font(.headline)
                        .lineLimit(1)
                        .widgetAccentable()
                    Text("完成 \(g.isDone ? "100%" : formatPercent(g.percent, isDone: g.isDone)) · \(remainingText(g))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            } else {
                Text("小目标：还没有目标")
                    .font(.headline)
                    .lineLimit(1)
            }
        }
    }
}

// MARK: - Widget 定义

struct GoalWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "GoalWidget", provider: GoalProvider()) { entry in
            GoalWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("小目标进度")
        .description("在桌面查看目标完成百分比、已存金额和还剩多少天。")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

@main
struct GoalDaysWidgets: WidgetBundle {
    var body: some Widget {
        GoalWidget()
    }
}
