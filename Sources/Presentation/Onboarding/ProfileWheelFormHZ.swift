// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct ProfileDraftHZ: Equatable {
    var sexHZValue: SexHZValue = .unsetHZValue
    var ageHZValue: Int? = 30
    var heightHZCm: Double? = 170
    var weightHZKg: Double? = 60
    var usesHZMetric: Bool = Locale.current.measurementSystem != .us
    var heightHZTouched = false
    var weightHZTouched = false

    init() {}

    init(profileHZValue: ProfileHZValue) {
        sexHZValue = profileHZValue.profileHZSex
        ageHZValue = profileHZValue.profileHZAge ?? 30
        heightHZCm = profileHZValue.profileHZHeightCm
        weightHZKg = profileHZValue.profileHZWeightKg
        usesHZMetric = profileHZValue.profileHUsesMetric
        heightHZTouched = profileHZValue.profileHZHeightCm != nil
        weightHZTouched = profileHZValue.profileHZWeightKg != nil
    }

    var isCompleteHZ: Bool {
        sexHZValue != .unsetHZValue && heightHZCm != nil && weightHZKg != nil && heightHZTouched && weightHZTouched
    }

    func profileHZValue(healthKitRequestedHZValue: Bool) -> ProfileHZValue {
        var birthDateHZValue: Date?
        if let ageHZValue {
            birthDateHZValue = Calendar.current.date(byAdding: .year, value: -ageHZValue, to: Date())
        }
        return ProfileHZValue(
            profileHZSex: sexHZValue,
            profileHZBirthDate: birthDateHZValue,
            profileHZHeightCm: heightHZCm,
            profileHZWeightKg: weightHZKg,
            profileHUsesMetric: usesHZMetric,
            profileHZHealthKitRequested: healthKitRequestedHZValue
        )
    }
}

struct ProfileWheelFormHZ: View {
    @Binding var draftHZValue: ProfileDraftHZ
    var showsHeaderHZValue: Bool = true

    private let agesHZ = Array(5...120)
    private let heightsHZ = Array(30...270)
    private let weightsHZ = Array(1...300)

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if showsHeaderHZValue {
                Text("关于你")
                    .font(.hzTitle2)
                    .foregroundStyle(HZTheme.primaryHZText)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("性别")
                    .font(.hzSubheadline.weight(.semibold))
                    .foregroundStyle(HZTheme.secondaryHZText)
                Picker("性别", selection: $draftHZValue.sexHZValue) {
                    Text("男").tag(SexHZValue.maleHZValue)
                    Text("女").tag(SexHZValue.femaleHZValue)
                    Text("其它").tag(SexHZValue.otherHZValue)
                }
                .pickerStyle(.segmented)
            }

            wheelGroupHZ(titleHZValue: "年龄") {
                HStack(spacing: 0) {
                    Picker("年龄", selection: ageBindingHZ) {
                        ForEach(agesHZ, id: \.self) { ageHZValue in
                            Text("\(ageHZValue)").tag(Optional(ageHZValue))
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: 110)
                    .clipped()
                    Text("岁")
                        .font(.hzBody)
                        .foregroundStyle(HZTheme.secondaryHZText)
                        .frame(width: 34, alignment: .leading)
                }
                .frame(height: 118)
            }

            wheelGroupHZ(titleHZValue: "身高") {
                HStack(spacing: 0) {
                    if draftHZValue.usesHZMetric {
                        Picker("身高", selection: heightMetricBindingHZ) {
                            ForEach(heightsHZ, id: \.self) { heightHZValue in
                                Text("\(heightHZValue)").tag(Optional(heightHZValue))
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxWidth: 100)
                        .clipped()
                    } else {
                        Picker("英尺", selection: feetBindingHZ) {
                            ForEach(0...11, id: \.self) { feetHZValue in
                                Text("\(feetHZValue)").tag(feetHZValue)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxWidth: 70)
                        .clipped()
                        Text("ft")
                            .font(.hzFootnote)
                            .foregroundStyle(HZTheme.secondaryHZText)
                        Picker("英寸", selection: inchesBindingHZ) {
                            ForEach(0...11, id: \.self) { inchHZValue in
                                Text("\(inchHZValue)").tag(inchHZValue)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxWidth: 70)
                        .clipped()
                        Text("in")
                            .font(.hzFootnote)
                            .foregroundStyle(HZTheme.secondaryHZText)
                    }
                    Picker("单位", selection: heightUnitBindingHZ) {
                        Text("cm").tag(0)
                        Text("ft / in").tag(1)
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 78)
                    .clipped()
                }
                .frame(height: 118)
            }

            wheelGroupHZ(titleHZValue: "体重") {
                HStack(spacing: 0) {
                    if draftHZValue.usesHZMetric {
                        Picker("体重", selection: weightMetricBindingHZ) {
                            ForEach(weightsHZ, id: \.self) { weightHZValue in
                                Text("\(weightHZValue)").tag(Optional(weightHZValue))
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxWidth: 100)
                        .clipped()
                    } else {
                        Picker("体重", selection: weightImperialBindingHZ) {
                            ForEach(Array(2...661), id: \.self) { weightHZValue in
                                Text("\(weightHZValue)").tag(Optional(weightHZValue))
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxWidth: 100)
                        .clipped()
                    }
                    Picker("单位", selection: weightUnitBindingHZ) {
                        Text("kg").tag(0)
                        Text("lb").tag(1)
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 74)
                    .clipped()
                }
                .frame(height: 118)
            }

            if !draftHZValue.isCompleteHZ {
                Text("请选择性别，并上下滚动身高与体重滚轮完成资料。")
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
    }

    @ViewBuilder
    private func wheelGroupHZ<ContentHZ: View>(titleHZValue: String, @ViewBuilder contentHZ: () -> ContentHZ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titleHZValue)
                .font(.hzSubheadline.weight(.semibold))
                .foregroundStyle(HZTheme.secondaryHZText)
            contentHZ()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(HZTheme.placeholderHZSurface.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var ageBindingHZ: Binding<Int?> {
        Binding(
            get: { draftHZValue.ageHZValue },
            set: { draftHZValue.ageHZValue = $0 }
        )
    }

    private var heightMetricBindingHZ: Binding<Int?> {
        Binding(
            get: { draftHZValue.heightHZCm.map { Int($0.rounded()) } },
            set: {
                draftHZValue.heightHZTouched = true
                draftHZValue.heightHZCm = Double($0 ?? 170)
            }
        )
    }

    private var heightUnitBindingHZ: Binding<Int> {
        Binding(
            get: { draftHZValue.usesHZMetric ? 0 : 1 },
            set: { draftHZValue.usesHZMetric = ($0 == 0) }
        )
    }

    private var totalInchesHZ: Double { (draftHZValue.heightHZCm ?? 170) / 2.54 }

    private var feetBindingHZ: Binding<Int> {
        Binding(
            get: { min(max(Int(floor(totalInchesHZ / 12)), 0), 11) },
            set: { feetHZValue in
                let inchHZValue = totalInchesHZ.truncatingRemainder(dividingBy: 12)
                draftHZValue.heightHZTouched = true
                draftHZValue.heightHZCm = (Double(feetHZValue) * 12 + inchHZValue) * 2.54
            }
        )
    }

    private var inchesBindingHZ: Binding<Int> {
        Binding(
            get: { min(max(Int(totalInchesHZ.truncatingRemainder(dividingBy: 12).rounded()), 0), 11) },
            set: { inchHZValue in
                let feetHZValue = floor(totalInchesHZ / 12)
                draftHZValue.heightHZTouched = true
                draftHZValue.heightHZCm = (feetHZValue * 12 + Double(inchHZValue)) * 2.54
            }
        )
    }

    private var weightMetricBindingHZ: Binding<Int?> {
        Binding(
            get: { draftHZValue.weightHZKg.map { Int($0.rounded()) } },
            set: {
                draftHZValue.weightHZTouched = true
                draftHZValue.weightHZKg = Double($0 ?? 60)
            }
        )
    }

    private var weightImperialBindingHZ: Binding<Int?> {
        Binding(
            get: { draftHZValue.weightHZKg.map { Int(($0 * 2.2046226218).rounded()) } },
            set: {
                draftHZValue.weightHZTouched = true
                draftHZValue.weightHZKg = Double($0 ?? 132) / 2.2046226218
            }
        )
    }

    private var weightUnitBindingHZ: Binding<Int> {
        Binding(
            get: { draftHZValue.usesHZMetric ? 0 : 1 },
            set: { draftHZValue.usesHZMetric = ($0 == 0) }
        )
    }
}
