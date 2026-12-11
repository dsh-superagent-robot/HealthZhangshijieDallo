// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI
import UIKit

struct AddDataHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue

    let measurementHZValue: MeasurementHZRecord
    let onSaveHZValue: (MeasurementHZRecord) -> Void

    @State private var moodHZValue: Int
    @State private var selectedTagsHZValue: Set<String>
    @State private var noteHZValue: String
    @State private var isSavingHZValue = false
    @State private var errorHZValue: String?

    private let moodsHZ = ["😭", "😔", "😐", "☺️", "😄"]

    init(measurementHZValue: MeasurementHZRecord, onSaveHZValue: @escaping (MeasurementHZRecord) -> Void) {
        self.measurementHZValue = measurementHZValue
        self.onSaveHZValue = onSaveHZValue
        _moodHZValue = State(initialValue: measurementHZValue.measurementHMood ?? 4)
        _selectedTagsHZValue = State(initialValue: Set(measurementHZValue.measurementHTagIDs))
        _noteHZValue = State(initialValue: measurementHZValue.measurementHNote)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("为这次测量添加一点背景")
                            .font(.hzTitle2)
                            .foregroundStyle(HZTheme.primaryHZText)
                        Text("心情、活动与备注会帮助你在未来更好地理解数据变化。")
                            .font(.hzSubheadline)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                    moodSectionHZ
                    activitySectionHZ
                    noteSectionHZ
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 110)
            }
            .scrollDismissesKeyboard(.interactively)
            Button {
                saveHZ()
            } label: {
                if isSavingHZValue { ProgressView().tint(.white) } else { Text("继续") }
            }
            .buttonStyle(HZPrimaryButtonStyle())
            .disabled(isSavingHZValue)
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(HZTheme.pageHZBackground.opacity(0.98).ignoresSafeArea(edges: .bottom))
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .alert("保存失败", isPresented: Binding(
            get: { errorHZValue != nil },
            set: { if !$0 { errorHZValue = nil } }
        )) {
            Button("好", role: .cancel) { errorHZValue = nil }
        } message: {
            Text(errorHZValue ?? "")
        }
        .accessibilityIdentifier("addDataScreen")
    }

    private var moodSectionHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 10) {
                Text("心情")
                    .font(.hzHeadline)
                    .foregroundStyle(HZTheme.primaryHZText)
                HStack(spacing: 12) {
                    ForEach(Array(moodsHZ.enumerated()), id: \.offset) { pairHZValue in
                        Button {
                            moodHZValue = pairHZValue.offset
                        } label: {
                            Text(pairHZValue.element)
                                .font(.system(size: 38))
                                .frame(maxWidth: .infinity)
                                .frame(height: 58)
                                .background(moodHZValue == pairHZValue.offset ? HZTheme.heartHZRed.opacity(0.16) : HZTheme.placeholderHZSurface.opacity(0.55))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(moodHZValue == pairHZValue.offset ? HZTheme.heartHZRed : Color.clear, lineWidth: 1.5)
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(["很难过", "难过", "平静", "微笑", "开心"][pairHZValue.offset])
                        .accessibilityIdentifier("mood_\(pairHZValue.offset)")
                    }
                }
            }
        }
    }

    private var activitySectionHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 10) {
                Text("活动标签")
                    .font(.hzHeadline)
                    .foregroundStyle(HZTheme.primaryHZText)
                Text("可以多选")
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    ForEach(storeHZValue.snapshotHZValue.activityTagHZRecords) { tagHZValue in
                        Button {
                            if selectedTagsHZValue.contains(tagHZValue.activityHZID) {
                                selectedTagsHZValue.remove(tagHZValue.activityHZID)
                            } else {
                                selectedTagsHZValue.insert(tagHZValue.activityHZID)
                            }
                        } label: {
                            VStack(spacing: 4) {
                                Text(tagHZValue.activityHEmoji)
                                    .font(.system(size: 24))
                                Text(tagHZValue.activityHZName)
                                    .font(.hzCaption)
                                    .foregroundStyle(HZTheme.primaryHZText)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(selectedTagsHZValue.contains(tagHZValue.activityHZID) ? HZTheme.heartHZRed.opacity(0.14) : HZTheme.placeholderHZSurface.opacity(0.55))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var noteSectionHZ: some View {
        HZCardHZ {
            VStack(alignment: .leading, spacing: 8) {
                Text("备注")
                    .font(.hzHeadline)
                    .foregroundStyle(HZTheme.primaryHZText)
                ZStack(alignment: .topLeading) {
                    if noteHZValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("例如：症状或异常感受")
                            .font(.hzBody)
                            .foregroundStyle(HZTheme.tertiaryHZText)
                            .padding(.top, 8)
                            .padding(.leading, 5)
                    }
                    TextEditor(text: $noteHZValue)
                        .font(.hzBody)
                        .foregroundStyle(HZTheme.primaryHZText)
                        .frame(minHeight: 96)
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                }
                Text("为这次测量添加评论或备注")
                    .font(.hzCaption)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
    }

    private func saveHZ() {
        guard !isSavingHZValue else { return }
        isSavingHZValue = true
        var updatedHZValue = measurementHZValue
        updatedHZValue.measurementHMood = moodHZValue
        updatedHZValue.measurementHTagIDs = Array(selectedTagsHZValue).sorted()
        updatedHZValue.measurementHNote = noteHZValue
        Task {
            defer { isSavingHZValue = false }
            do {
                _ = try await storeHZValue.applyHZ(.updateMeasurementHZRecord(updatedHZValue))
                onSaveHZValue(updatedHZValue)
            } catch {
                errorHZValue = error.localizedDescription
            }
        }
    }
}

enum ManualDataTypeHZ: String, CaseIterable {
    case bloodPressureHZType
    case oxygenHZType

    var titleHZ: String {
        switch self {
        case .bloodPressureHZType: "血压"
        case .oxygenHZType: "血氧"
        }
    }
}

struct ManualDataHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue

    let measurementHZValue: MeasurementHZRecord
    let onSaveHZValue: (MeasurementHZRecord) -> Void

    @State private var typeHZValue: ManualDataTypeHZ = .bloodPressureHZType
    @State private var systolicHZValue: Int
    @State private var diastolicHZValue: Int
    @State private var oxygenHZValue: Int
    @State private var isSavingHZValue = false
    @State private var errorHZValue: String?

    private let systolicRangeHZ = Array(60...260)
    private let diastolicRangeHZ = Array(30...160)
    private let oxygenRangeHZ = Array(70...100)

    init(measurementHZValue: MeasurementHZRecord, onSaveHZValue: @escaping (MeasurementHZRecord) -> Void) {
        self.measurementHZValue = measurementHZValue
        self.onSaveHZValue = onSaveHZValue
        _systolicHZValue = State(initialValue: Int(measurementHZValue.measurementHSystolic ?? 120))
        _diastolicHZValue = State(initialValue: Int(measurementHZValue.measurementHDiastolic ?? 80))
        _oxygenHZValue = State(initialValue: Int(measurementHZValue.measurementHOxygen ?? 98))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("脉迹无法直接测量血压或血氧，但你可以检查脉搏后手动记录这些数据。")
                    .font(.hzSubheadline)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .fixedSize(horizontal: false, vertical: true)
                Picker("类型", selection: $typeHZValue) {
                    ForEach(ManualDataTypeHZ.allCases, id: \.self) { typeHZValue in
                        Text(typeHZValue.titleHZ).tag(typeHZValue)
                    }
                }
                .pickerStyle(.segmented)
                if typeHZValue == .bloodPressureHZType {
                    HStack(spacing: 0) {
                        VStack(spacing: 2) {
                            Text("收缩压")
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.secondaryHZText)
                            Picker("收缩压", selection: $systolicHZValue) {
                                ForEach(systolicRangeHZ, id: \.self) { valueHZValue in
                                    Text("\(valueHZValue)").tag(valueHZValue)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(height: 130)
                            .clipped()
                        }
                        VStack(spacing: 2) {
                            Text("舒张压")
                                .font(.hzCaption)
                                .foregroundStyle(HZTheme.secondaryHZText)
                            Picker("舒张压", selection: $diastolicHZValue) {
                                ForEach(diastolicRangeHZ, id: \.self) { valueHZValue in
                                    Text("\(valueHZValue)").tag(valueHZValue)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(height: 130)
                            .clipped()
                        }
                    }
                    .padding()
                    .background(HZTheme.cardHZBackground)
                    .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
                    Text("单位：mmHg。建议在安静状态下测量。")
                        .font(.hzCaption)
                        .foregroundStyle(HZTheme.secondaryHZText)
                } else {
                    VStack(spacing: 2) {
                        Text("血氧饱和度")
                            .font(.hzCaption)
                            .foregroundStyle(HZTheme.secondaryHZText)
                        Picker("血氧", selection: $oxygenHZValue) {
                            ForEach(oxygenRangeHZ, id: \.self) { valueHZValue in
                                Text("\(valueHZValue)%").tag(valueHZValue)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(height: 130)
                        .clipped()
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(HZTheme.cardHZBackground)
                    .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
                }
                Button {
                    saveHZ()
                } label: {
                    if isSavingHZValue { ProgressView().tint(.white) } else { Text("添加") }
                }
                .buttonStyle(HZPrimaryButtonStyle())
                .disabled(isSavingHZValue)
                if let errorHZValue {
                    Text(errorHZValue)
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.heartHZRed)
                }
            }
            .padding(18)
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .navigationTitle("添加数据")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("关闭") { dismissHZValue() }
            }
        }
        .accessibilityIdentifier("manualDataScreen")
    }

    private func saveHZ() {
        guard !isSavingHZValue else { return }
        isSavingHZValue = true
        var updatedHZValue = measurementHZValue
        if typeHZValue == .bloodPressureHZType {
            updatedHZValue.measurementHSystolic = Double(systolicHZValue)
            updatedHZValue.measurementHDiastolic = Double(diastolicHZValue)
        } else {
            updatedHZValue.measurementHOxygen = Double(oxygenHZValue)
        }
        Task {
            defer { isSavingHZValue = false }
            do {
                _ = try await storeHZValue.applyHZ(.updateMeasurementHZRecord(updatedHZValue))
                onSaveHZValue(updatedHZValue)
                dismissHZValue()
            } catch {
                errorHZValue = error.localizedDescription
            }
        }
    }
}
