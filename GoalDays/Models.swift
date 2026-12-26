import Foundation
import SwiftUI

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

// MARK: - 计算

extension Goal {
    static let cal = Calendar.current

    var saved: Double { entries.reduce(0) { $0 + $1.amount } }
    var remainingAmount: Double { max(0, target - saved) }
    var fraction: Double { target > 0 ? saved / target : 0 }
    /// 实际完成百分比（可能超过 100）
    var percent: Double { max(0, fraction * 100) }
    var displayedPercent: Double { min(100, percent) }
    var isDone: Bool { target > 0 && saved >= target }

    var percentText: String {
        if isDone { return "100%" }
        if percent >= 10 { return String(format: "%.1f%%", percent) }
        return String(format: "%.2f%%", percent)
    }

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

// MARK: - 金额格式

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

// MARK: - 存储

final class GoalStore: ObservableObject {
    @Published var goals: [Goal] = [] {
        didSet { save() }
    }

    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("goals.json")
    }()

    init() {
        load()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .secondsSince1970
        if let list = try? dec.decode([Goal].self, from: data) {
            goals = list
        }
    }

    private func save() {
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .secondsSince1970
        if let data = try? enc.encode(goals) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    func add(_ g: Goal) {
        goals.insert(g, at: 0)
    }

    func update(_ g: Goal) {
        guard let i = goals.firstIndex(where: { $0.id == g.id }) else { return }
        goals[i] = g
    }

    func delete(id: UUID) {
        goals.removeAll { $0.id == id }
    }

    func addEntry(_ entry: GoalEntry, to goalID: UUID) {
        guard let i = goals.firstIndex(where: { $0.id == goalID }) else { return }
        goals[i].entries.append(entry)
    }

    func deleteEntry(_ entryID: UUID, from goalID: UUID) {
        guard let i = goals.firstIndex(where: { $0.id == goalID }) else { return }
        goals[i].entries.removeAll { $0.id == entryID }
    }
}
