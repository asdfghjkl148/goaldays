import SwiftUI
import UIKit

func hideKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}

struct NewGoalView: View {
    @EnvironmentObject var store: GoalStore
    @Environment(\.dismiss) private var dismiss

    let editing: Goal?

    @State private var name: String = ""
    @State private var targetText: String = ""
    @State private var daysText: String = "365"
    @State private var startDate: Date = Date()
    @FocusState private var focused: Field?

    enum Field { case name, target, days }

    private let dayPresets = [30, 100, 365, 1000]
    private let blue = Color(red: 0.12, green: 0.42, blue: 1.0)

    init(editing: Goal?) {
        self.editing = editing
        if let g = editing {
            _name = State(initialValue: g.name)
            _targetText = State(initialValue: Self.numText(g.target))
            let cal = Calendar.current
            let days = cal.dateComponents([.day], from: cal.startOfDay(for: g.startDate), to: cal.startOfDay(for: g.endDate)).day ?? 365
            _daysText = State(initialValue: "\(max(1, days))")
            _startDate = State(initialValue: g.startDate)
        }
    }

    private static func numText(_ v: Double) -> String {
        if abs(v - v.rounded()) < 0.005 { return "\(Int(v.rounded()))" }
        return String(format: "%.2f", v)
    }

    private var parsedTarget: Double {
        Double(targetText.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces)) ?? 0
    }

    private var parsedDays: Int {
        Int(daysText.trimmingCharacters(in: .whitespaces)) ?? 0
    }

    private var canSave: Bool {
        parsedTarget > 0 && parsedDays > 0 && parsedDays <= 36500
    }

    private var previewEnd: Date {
        let cal = Calendar.current
        let s = cal.startOfDay(for: startDate)
        return cal.date(byAdding: .day, value: max(1, parsedDays), to: s) ?? s
    }

    private var dailyText: String {
        guard parsedTarget > 0, parsedDays > 0 else { return "—" }
        return money(parsedTarget / Double(parsedDays))
    }

    var body: some View {
        ZStack {
            GlassBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(editing == nil ? "新建目标" : "编辑目标")
                        .font(.system(size: 32, weight: .bold))
                        .padding(.top, 46)

                    Text("定下目标金额和天数，每天记一笔，会自动算完成到百分之多少。")
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)

                    VStack(spacing: 0) {
                        row {
                            Text("名称")
                                .foregroundStyle(.secondary)
                            TextField("例如：攒 5000 元", text: $name)
                                .focused($focused, equals: .name)
                                .submitLabel(.done)
                                .multilineTextAlignment(.trailing)
                        }
                        divider
                        row {
                            Text("目标金额")
                                .foregroundStyle(.secondary)
                            TextField("5000", text: $targetText)
                                .keyboardType(.decimalPad)
                                .focused($focused, equals: .target)
                                .multilineTextAlignment(.trailing)
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                            Text("元")
                                .foregroundStyle(.secondary)
                        }
                        divider
                        row {
                            Text("多少天内完成")
                                .foregroundStyle(.secondary)
                            TextField("365", text: $daysText)
                                .keyboardType(.numberPad)
                                .focused($focused, equals: .days)
                                .multilineTextAlignment(.trailing)
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                            Text("天")
                                .foregroundStyle(.secondary)
                        }
                        divider
                        row {
                            Text("开始日期")
                                .foregroundStyle(.secondary)
                            Spacer()
                            DatePicker("", selection: $startDate, displayedComponents: .date)
                                .labelsHidden()
                                .environment(\.locale, Locale(identifier: "zh_CN"))
                        }
                    }
                    .glassCard(cornerRadius: 22)
                    .padding(.top, 22)

                    // 天数快捷
                    HStack(spacing: 8) {
                        ForEach(dayPresets, id: \.self) { d in
                            Button {
                                daysText = "\(d)"
                            } label: {
                                Text("\(d) 天")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(parsedDays == d ? Color.white : Color.primary)
                                    .padding(.horizontal, 13)
                                    .padding(.vertical, 8)
                                    .background {
                                        if parsedDays == d {
                                            Capsule().fill(LinearGradient(colors: [blue, Color(red: 0.30, green: 0.70, blue: 1.0)],
                                                                          startPoint: .topLeading, endPoint: .bottomTrailing))
                                        } else {
                                            Capsule().fill(Color.primary.opacity(0.07))
                                                .overlay(Capsule().strokeBorder(Color.white.opacity(0.45), lineWidth: 1))
                                        }
                                    }
                            }
                        }
                    }
                    .padding(.top, 14)

                    // 预览
                    VStack(spacing: 0) {
                        row {
                            Text("截止日期")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(Goal.shortDate(previewEnd))
                                .font(.system(size: 16, weight: .semibold))
                        }
                        divider
                        row {
                            Text("平均每天要存")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(dailyText)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(blue)
                        }
                    }
                    .glassCard(cornerRadius: 22)
                    .padding(.top, 18)

                    Button {
                        save()
                    } label: {
                        Text(editing == nil ? "开始" : "保存")
                    }
                    .buttonStyle(GlassPrimaryButtonStyle())
                    .disabled(!canSave)
                    .padding(.top, 26)
                    .padding(.bottom, 40)
                }
                .padding(.horizontal, 20)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .overlay(alignment: .topTrailing) {
            Button {
                hideKeyboard()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 34, height: 34)
                    .background(.ultraThinMaterial, in: Circle())
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.55), lineWidth: 1))
            }
            .padding(.top, 16)
            .padding(.trailing, 16)
            .accessibilityLabel("关闭")
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("完成") {
                    focused = nil
                }
            }
        }
        .onTapGesture {
            hideKeyboard()
        }
    }

    private func row<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        HStack(spacing: 10, content: content)
            .font(.system(size: 16))
            .padding(.horizontal, 16)
            .frame(minHeight: 56)
    }

    private var divider: some View {
        Divider()
            .opacity(0.45)
            .padding(.leading, 16)
    }

    private func save() {
        guard canSave else { return }
        let cal = Calendar.current
        let start = cal.startOfDay(for: startDate)
        let end = cal.date(byAdding: .day, value: parsedDays, to: start) ?? start
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if var old = editing {
            old.name = trimmed.isEmpty ? old.name : trimmed
            old.target = parsedTarget
            old.startDate = start
            old.endDate = end
            store.update(old)
        } else {
            let g = Goal(name: trimmed.isEmpty ? "我的目标" : trimmed, target: parsedTarget, startDate: start, endDate: end)
            store.add(g)
        }
        dismiss()
    }
}
