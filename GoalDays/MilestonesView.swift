import SwiftUI

struct MilestonesView: View {
    @EnvironmentObject var store: GoalStore
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 14) {
                    ruleCard
                    if store.milestones.isEmpty {
                        emptyCard
                    } else {
                        ForEach(store.milestones) { m in
                            MilestoneCard(m: m)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 118)
            }
            .navigationTitle("里程碑")
        }
    }

    private var ruleCard: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [Color(red: 1.0, green: 0.78, blue: 0.25), Color(red: 1.0, green: 0.55, blue: 0.12)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 40, height: 40)
                Image(systemName: "trophy.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("怎么算里程碑")
                    .font(.system(size: 15, weight: .bold))
                Text("每次「记一笔」后，只要完成进度比按天平均应到的进度快 40% 以上（完成 % ≥ 平均进度 × 1.4），就会自动记在这里，每个目标每天最多记一条。")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 24)
    }

    private var emptyCard: some View {
        VStack(spacing: 10) {
            Image(systemName: "trophy")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(.orange.opacity(0.8))
            Text("还没有里程碑")
                .font(.headline)
            Text("多存一点、跑赢平均每天的节奏，\n超过了这里就会自动出现 🏆")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 34)
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity)
        .glassCard(cornerRadius: 26)
    }
}

struct MilestoneCard: View {
    let m: Milestone

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Color(red: 1.0, green: 0.80, blue: 0.30), Color(red: 1.0, green: 0.55, blue: 0.12)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 40, height: 40)
                        .shadow(color: Color.orange.opacity(0.45), radius: 8, x: 0, y: 4)
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(m.goalName)
                        .font(.system(size: 17, weight: .bold))
                        .lineLimit(1)
                    Text("\(Self.dateText(m.date)) · 第 \(m.dayNumber) / \(m.totalDays) 天")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("快 \(Int(m.leadPercent.rounded()))%")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        LinearGradient(colors: [Color(red: 1.0, green: 0.62, blue: 0.15), Color(red: 1.0, green: 0.42, blue: 0.20)],
                                       startPoint: .leading, endPoint: .trailing),
                        in: Capsule()
                    )
            }

            HStack(spacing: 0) {
                cell(title: "当时完成", value: formatPercent(m.percent, isDone: m.percent >= 100), color: Color(red: 0.12, green: 0.42, blue: 1.0))
                cell(title: "平均每天应到", value: String(format: "%.1f%%", m.averagePercent), color: .primary)
                cell(title: "已存 / 目标", value: "\(money(m.saved)) / \(money(m.target))", color: .primary)
            }

            if !m.note.isEmpty {
                Text("备注：\(m.note)")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 26)
    }

    private func cell(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }

    private static func dateText(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 HH:mm"
        return f.string(from: d)
    }
}
