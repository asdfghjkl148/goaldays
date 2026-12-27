import Foundation

// 主 App 与小组件共用：数据结构 + 金额格式 + App Group 存储

struct GoalSnapshot: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var target: Double
    var saved: Double
    var percent: Double          // 实际完成百分比（可超过 100）
    var remainingDays: Int       // 还剩几天（过期 = 负数）
    var dayNumber: Int
    var totalDays: Int
    var isDone: Bool
    var todayTotal: Double
    var updatedAt: Date
}

struct GoalSnapshotFile: Codable {
    var goals: [GoalSnapshot]
    var updatedAt: Date
}

enum SharedData {
    static let appGroup = "group.com.asdfghjkl.goaldays"
    static let key = "goalSnapshot.v1"

    static func write(_ snapshot: GoalSnapshotFile) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        let d = UserDefaults(suiteName: appGroup)
        d?.set(data, forKey: key)
        d?.synchronize()
    }

    static func read() -> GoalSnapshotFile? {
        guard let data = UserDefaults(suiteName: appGroup)?.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(GoalSnapshotFile.self, from: data)
    }
}

// MARK: - 金额格式（主 App 和小组件都用）

func money(_ v: Double) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.maximumFractionDigits = 2
    f.minimumFractionDigits = 0
    let n = f.string(from: NSNumber(value: v)) ?? "\(v)"
    return "¥" + n
}

func moneySigned(_ v: Double) -> String {
    (v >= 0 ? "+" : "-") + money(abs(v))
}

func formatPercent(_ percent: Double, isDone: Bool) -> String {
    if isDone { return "100%" }
    if percent >= 10 { return String(format: "%.1f%%", percent) }
    return String(format: "%.2f%%", percent)
}
