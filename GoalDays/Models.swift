import Foundation
import SwiftUI
import WidgetKit

// MARK: - 数据模型

struct GoalEntry: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var day: Date            // 当天 00:00
    var amount: Double
    var note: String = ""
    var createdAt: Date = Date()
}

struct Goal: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    var target: Double
    var startDate: Date      // 00:00
    var endDate: Date        // 00:00（截止日）
    var entries: [GoalEntry] = []
    var createdAt: Date = Date()
}

/// 里程碑：某次记账后，完成进度比「按天平均应完成的进度」快 40% 以上时自动记一条
struct Milestone: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var goalID: UUID
    var goalName: String
    var date: Date
    var dayNumber: Int
    var totalDays: Int
    var percent: Double          // 当时完成 %
    var averagePercent: Double   // 按平均每天进度，当时应完成 %
    var leadPercent: Double      // 比平均进度快多少 %（40 = 快 40%）
    var saved: Double
    var target: Double
    var note: String = ""
}

// MARK: - 计算

extension Goal {
    static let cal = Calendar.current
    /// 比平均每天进度快多少算里程碑（0.4 = 40%）
    static let milestoneLeadRatio: Double = 1.4

    var saved: Double { entries.reduce(0) { $0 + $1.amount } }
    var remainingAmount: Double { max(0, target - saved) }
    var fraction: Double { target > 0 ? saved / target : 0 }
    /// 实际完成百分比（可能超过 100）
    var percent: Double { max(0, fraction * 100) }
    var displayedPercent: Double { min(100, percent) }
    var isDone: Bool { target > 0 && saved >= target }

    var percentText: String { formatPercent(percent, isDone: isDone) }

    /// 总天数（开始日到截止日）
    var totalDays: Int {
        let s = Goal.cal.startOfDay(for: startDate)
        let e = Goal.cal.startOfDay(for: endDate)
        return max(1, Goal.cal.dateComponents([.day], from: s, to: e).day ?? 1)
    }

    /// 从开始日到今天过了几天（开始当天 = 0）
    func elapsedDays(on date: Date = Date()) -> Int {
        let s = Goal.cal.startOfDay(for: startDate)
        let t = Goal.cal.startOfDay(for: date)
        return Goal.cal.dateComponents([.day], from: s, to: t).day ?? 0
    }

    /// 距截止日还剩几天（截止日当天 = 0，过期 = 负数）
    func remainingDays(on date: Date = Date()) -> Int {
        let t = Goal.cal.startOfDay(for: date)
        let e = Goal.cal.startOfDay(for: endDate)
        return Goal.cal.dateComponents([.day], from: t, to: e).day ?? 0
    }

    /// 今天是第几天（从 1 开始）
    func dayNumber(on date: Date = Date()) -> Int {
        min(max(1, elapsedDays(on: date) + 1), totalDays)
    }

    func isExpired(on date: Date = Date()) -> Bool { remainingDays(on: date) < 0 }
    func isNotStarted(on date: Date = Date()) -> Bool { elapsedDays(on: date) < 0 }

    /// 时间进度 0~1
    func timeFraction(on date: Date = Date()) -> Double {
        let e = Double(max(0, elapsedDays(on: date)))
        return max(0, min(1, e / Double(totalDays)))
    }

    /// 按「平均每天」进度，到今天为止应完成的百分比
    func averagePercent(on date: Date = Date()) -> Double {
        Double(dayNumber(on: date)) / Double(totalDays) * 100
    }

    func total(on day: Date) -> Double {
        let d = Goal.cal.startOfDay(for: day)
        return entries.filter { Goal.cal.isDate($0.day, inSameDayAs: d) }.reduce(0) { $0 + $1.amount }
    }

    var todayTotal: Double { total(on: Date()) }

    /// 建议每天存多少
    var suggestedDaily: Double {
        let left = max(1, remainingDays() + 1)
        return remainingAmount / Double(left)
    }

    func snapshot(on date: Date = Date()) -> GoalSnapshot {
        GoalSnapshot(id: id, name: name, target: target, saved: saved, percent: percent,
                     remainingDays: remainingDays(on: date), dayNumber: dayNumber(on: date),
                     totalDays: totalDays, isDone: isDone, todayTotal: todayTotal, updatedAt: Date())
    }

    /// 日期 → "12月26日 周五"
    static func dayTitle(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 EEEE"
        return f.string(from: d)
    }

    static func shortDate(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy年M月d日"
        return f.string(from: d)
    }
}

// MARK: - 存储

final class GoalStore: ObservableObject {
    @Published var goals: [Goal] = [] {
        didSet { save() }
    }
    @Published var milestones: [Milestone] = [] {
        didSet { saveMilestones() }
    }

    private let goalsURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("goals.json")
    }()
    private let milestonesURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("milestones.json")
    }()

    init() {
        load()
    }

    private func load() {
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .secondsSince1970
        if let data = try? Data(contentsOf: goalsURL), let list = try? dec.decode([Goal].self, from: data) {
            goals = list
        }
        if let data = try? Data(contentsOf: milestonesURL), let list = try? dec.decode([Milestone].self, from: data) {
            milestones = list
        }
        pushSnapshot(reloadWidget: true)
    }

    private func save() {
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .secondsSince1970
        if let data = try? enc.encode(goals) {
            try? data.write(to: goalsURL, options: .atomic)
        }
        pushSnapshot(reloadWidget: true)
    }

    private func saveMilestones() {
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .secondsSince1970
        if let data = try? enc.encode(milestones) {
            try? data.write(to: milestonesURL, options: .atomic)
        }
    }

    /// 把各目标当前状态写到 App Group，供桌面小组件读取
    private func pushSnapshot(reloadWidget: Bool) {
        let file = GoalSnapshotFile(goals: goals.map { $0.snapshot() }, updatedAt: Date())
        SharedData.write(file)
        if reloadWidget {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    func add(_ g: Goal) {
        goals.insert(g, at: 0)
    }

    func update(_ g: Goal) {
        guard let i = goals.firstIndex(where: { $0.id == g.id }) else { return }
        goals[i] = g
        // 目标名改了，同步一下里程碑里的名字
        for j in milestones.indices where milestones[j].goalID == g.id {
            milestones[j].goalName = g.name
        }
    }

    func delete(id: UUID) {
        goals.removeAll { $0.id == id }
        milestones.removeAll { $0.goalID == id }
    }

    func addEntry(_ entry: GoalEntry, to goalID: UUID) {
        guard let i = goals.firstIndex(where: { $0.id == goalID }) else { return }
        goals[i].entries.append(entry)
        checkMilestone(after: goals[i], entry: entry)
    }

    func deleteEntry(_ entryID: UUID, from goalID: UUID) {
        guard let i = goals.firstIndex(where: { $0.id == goalID }) else { return }
        goals[i].entries.removeAll { $0.id == entryID }
    }

    // MARK: 里程碑判定

    /// 记账后：如果完成进度 ≥ 按天平均应完成进度 × 1.4（快 40% 以上），记一个里程碑（同一目标同一天只记一次）
    private func checkMilestone(after g: Goal, entry: GoalEntry) {
        let now = Date()
        let avg = g.averagePercent(on: now)
        guard avg > 0 else { return }
        let pct = g.percent
        guard pct >= avg * Goal.milestoneLeadRatio else { return }
        let sameDay = milestones.contains { m in
            m.goalID == g.id && Calendar.current.isDate(m.date, inSameDayAs: now)
        }
        if sameDay { return }
        let m = Milestone(goalID: g.id, goalName: g.name, date: now,
                          dayNumber: g.dayNumber(on: now), totalDays: g.totalDays,
                          percent: pct, averagePercent: avg,
                          leadPercent: max(0, (pct / avg - 1) * 100),
                          saved: g.saved, target: g.target, note: entry.note)
        milestones.insert(m, at: 0)
    }
}
