import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: GoalStore
    @State private var showNew = false

    var body: some View {
        NavigationStack {
            ZStack {
                if store.goals.isEmpty {
                    emptyView
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(store.goals) { goal in
                                NavigationLink {
                                    GoalDetailView(goalID: goal.id)
                                } label: {
                                    GoalCard(goal: goal)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        store.delete(id: goal.id)
                                    } label: {
                                        Label("删除目标", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 8)
                        .padding(.bottom, 118)
                    }
                }
            }
            .navigationTitle("小目标")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showNew = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .semibold))
                    }
                    .accessibilityLabel("新建目标")
                }
            }
            .sheet(isPresented: $showNew) {
                NewGoalView(editing: nil)
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "target")
                .font(.system(size: 50, weight: .light))
                .foregroundStyle(.blue)
            Text("还没有目标")
                .font(.title3.weight(.bold))
            Text("点右上角 ＋ 定个目标，每天记一笔，\n进度、百分比、剩余天数自动算。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 36)
        .padding(.horizontal, 24)
        .glassCard(cornerRadius: 28)
        .padding(.horizontal, 22)
    }
}

// MARK: - 首页目标卡片（液态玻璃）

struct GoalCard: View {
    let goal: Goal

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(goal.name)
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Spacer(minLength: 8)
                if goal.isDone {
                    Text("已达成 🎉")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.green)
                } else {
                    Text(goal.percentText)
                        .font(.system(size: 23, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color(red: 0.12, green: 0.42, blue: 1.0))
                }
            }

            ProgressBar(value: goal.displayedPercent / 100)

            HStack(alignment: .firstTextBaseline) {
                Text("\(money(goal.saved)) / \(money(goal.target))")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)
                Spacer()
                Text(remainingText)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(goal.isExpired() ? Color.red : Color.secondary)
            }

            HStack(spacing: 8) {
                if goal.todayTotal > 0 {
                    Label("今日已存 \(money(goal.todayTotal))", systemImage: "checkmark.circle.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.green)
                } else {
                    Label("今天还没记", systemImage: "circle")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("第 \(goal.dayNumber()) / \(goal.totalDays) 天")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 26)
    }

    private var remainingText: String {
        let r = goal.remainingDays()
        if r < 0 { return "已过期 \(-r) 天" }
        if r == 0 { return "今天截止" }
        return "还剩 \(r) 天"
    }
}

// MARK: - 进度条

struct ProgressBar: View {
    let value: Double     // 0~1
    var height: CGFloat = 12

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.primary.opacity(0.08))
                    .overlay(Capsule().strokeBorder(Color.white.opacity(0.35), lineWidth: 0.5))
                Capsule()
                    .fill(
                        LinearGradient(colors: [Color(red: 0.16, green: 0.50, blue: 1.0), Color(red: 0.36, green: 0.80, blue: 1.0)],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(width: max(geo.size.height, geo.size.width * min(1, max(0, value))))
                    .overlay(
                        Capsule().fill(LinearGradient(colors: [Color.white.opacity(0.55), Color.white.opacity(0)],
                                                      startPoint: .top, endPoint: .bottom))
                    )
                    .shadow(color: Color(red: 0.2, green: 0.55, blue: 1.0).opacity(0.45), radius: 5, x: 0, y: 2)
                    .opacity(value <= 0 ? 0 : 1)
            }
        }
        .frame(height: height)
    }
}
