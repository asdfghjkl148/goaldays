import SwiftUI

struct DayGroup: Identifiable {
    let day: Date
    let items: [GoalEntry]
    var id: Date { day }
    var total: Double { items.reduce(0) { $0 + $1.amount } }
}

struct GoalDetailView: View {
    @EnvironmentObject var store: GoalStore
    @Environment(\.dismiss) private var dismiss

    let goalID: UUID

    @State private var amountText = ""
    @State private var noteText = ""
    @State private var showEdit = false
    @State private var confirmDelete = false

    private var goal: Goal? { store.goals.first { $0.id == goalID } }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if let goal = goal {
                ScrollView {
                    VStack(spacing: 16) {
                        headerCard(goal)
                        todayCard(goal)
                        recordsSection(goal)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 30)
                }
                .scrollDismissesKeyboard(.interactively)
            } else {
                Text("目标已删除")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(goal?.name ?? "目标")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        showEdit = true
                    } label: {
                        Label("编辑目标", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        confirmDelete = true
                    } label: {
                        Label("删除目标", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 18, weight: .semibold))
                }
                .accessibilityLabel("更多")
            }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完成") { hideKeyboard() }
            }
        }
        .sheet(isPresented: $showEdit) {
            if let g = goal {
                NewGoalView(editing: g)
            }
        }
        .confirmationDialog("删除这个目标？", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                store.delete(id: goalID)
                dismiss()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("它的所有记录也会一起删掉。")
        }
    }

    // MARK: 顶部进度卡

    private func headerCard(_ g: Goal) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(g.isDone ? "已完成" : "完成进度")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text(g.isDone ? "100%" : g.percentText)
                        .font(.system(size: 46, weight: .heavy, design: .rounded))
                        .foregroundStyle(g.isDone ? Color.green : Color.blue)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 8) {
                    VStack(alignment: .trailing, spacing: 1) {
                        Text("已存")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                        Text(money(g.saved))
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                    }
                    VStack(alignment: .trailing, spacing: 1) {
                        Text("目标")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                        Text(money(g.target))
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }
            }

            ProgressBar(value: g.displayedPercent / 100, height: 14)

            HStack {
                if g.isDone {
                    Text("🎉 目标达成！")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.green)
                } else {
                    Text("还差 \(money(g.remainingAmount))")
                        .font(.system(size: 14, weight: .semibold))
                }
                Spacer()
                Text("时间已过 \(Int((g.timeFraction() * 100).rounded()))%")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            Divider()

            HStack(spacing: 0) {
                statCell(
                    value: "\(g.dayNumber())",
                    unit: "天",
                    caption: "已进行（共 \(g.totalDays) 天）"
                )
                statCell(
                    value: g.remainingDays() < 0 ? "0" : "\(g.remainingDays())",
                    unit: "天",
                    caption: g.remainingDays() < 0 ? "已过期 \(-g.remainingDays()) 天" : "还剩"
                )
                statCell(
                    value: g.isDone ? "0" : money(g.suggestedDaily),
                    unit: "",
                    caption: g.isDone ? "已完成" : "建议每天存"
                )
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private func statCell(value: String, unit: String, caption: String) -> some View {
        VStack(spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            Text(caption)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: 今日记账卡

    private func todayCard(_ g: Goal) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("今天 · \(Goal.dayTitle(Date()))")
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                if g.todayTotal > 0 {
                    Text("今日已记 \(money(g.todayTotal))")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.green)
                }
            }

            HStack(spacing: 10) {
                HStack(spacing: 4) {
                    Text("¥")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.secondary)
                    TextField("今天存了多少", text: $amountText)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                }
                .padding(.horizontal, 12)
                .frame(height: 46)
                .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))
                .frame(width: 150)
            }

            TextField("备注（可选），比如：发工资存了一笔", text: $noteText)
                .font(.system(size: 15))
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))

            Button {
                addEntry(to: g)
            } label: {
                Text("记一笔")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(canAdd ? Color.blue : Color.gray.opacity(0.45), in: RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!canAdd)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private var parsedAmount: Double {
        Double(amountText.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces)) ?? 0
    }

    private var canAdd: Bool { parsedAmount > 0 }

    private func addEntry(to g: Goal) {
        guard canAdd else { return }
        let entry = GoalEntry(day: Calendar.current.startOfDay(for: Date()),
                              amount: parsedAmount,
                              note: noteText.trimmingCharacters(in: .whitespacesAndNewlines),
                              createdAt: Date())
        withAnimation(.easeOut(duration: 0.2)) {
            store.addEntry(entry, to: g.id)
        }
        amountText = ""
        noteText = ""
        hideKeyboard()
    }

    // MARK: 记录列表

    private func recordsSection(_ g: Goal) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("记录")
                .font(.system(size: 18, weight: .bold))
                .padding(.top, 4)

            if g.entries.isEmpty {
                Text("还没有记录。每天存了钱，就在上面记一笔，进度会自动更新。")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
            } else {
                ForEach(grouped(g.entries)) { group in
                    VStack(spacing: 0) {
                        HStack {
                            Text(Goal.dayTitle(group.day))
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("当日合计 \(moneySigned(group.total))")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(group.total >= 0 ? Color.blue : Color.red)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)

                        ForEach(group.items) { e in
                            Divider().padding(.leading, 16)
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(e.note.isEmpty ? "无备注" : e.note)
                                        .font(.system(size: 15))
                                        .foregroundStyle(e.note.isEmpty ? .secondary : .primary)
                                        .lineLimit(3)
                                    Text(Self.timeText(e.createdAt))
                                        .font(.system(size: 11))
                                        .foregroundStyle(.tertiary)
                                }
                                Spacer()
                                Text(moneySigned(e.amount))
                                    .font(.system(size: 17, weight: .bold, design: .rounded))
                                    .foregroundStyle(e.amount >= 0 ? Color.green : Color.red)
                                Button {
                                    withAnimation(.easeOut(duration: 0.2)) {
                                        store.deleteEntry(e.id, from: g.id)
                                    }
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.system(size: 14))
                                        .foregroundStyle(.secondary)
                                        .padding(6)
                                }
                                .accessibilityLabel("删除这条记录")
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                        }
                    }
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                }
            }
        }
    }

    private func grouped(_ entries: [GoalEntry]) -> [DayGroup] {
        let cal = Calendar.current
        let dict = Dictionary(grouping: entries) { cal.startOfDay(for: $0.day) }
        return dict.keys.sorted(by: >).map { key in
            DayGroup(day: key, items: dict[key]!.sorted { $0.createdAt > $1.createdAt })
        }
    }

    private static func timeText(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "HH:mm 记录"
        return f.string(from: d)
    }
}
