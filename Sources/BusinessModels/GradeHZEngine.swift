// Architecture: FunctionalCoreShell
// Layer: Domain

import Foundation

enum TierHZ: String, Codable, CaseIterable, Sendable {
    case undefinedHZTier
    case veryLowHZTier
    case lowHZTier
    case normalHZTier
    case highHZTier
    case goodHZTier
    case badHZTier
    case veryHealthyHZTier
    case healthyHZTier
    case veryHighHZTier
    case aboveNormalHZTier
    case elevatedHZTier
    case smallHZTier

    init?(tableHZName: String) {
        switch tableHZName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "very low": self = .veryLowHZTier
        case "low": self = .lowHZTier
        case "normal": self = .normalHZTier
        case "high": self = .highHZTier
        case "good": self = .goodHZTier
        case "bad": self = .badHZTier
        case "very healthy": self = .veryHealthyHZTier
        case "healthy": self = .healthyHZTier
        case "very high": self = .veryHighHZTier
        case "above normal": self = .aboveNormalHZTier
        case "elevated": self = .elevatedHZTier
        case "small": self = .smallHZTier
        default: return nil
        }
    }

    var displayHZEnglish: String {
        switch self {
        case .undefinedHZTier: "Undefined"
        case .veryLowHZTier: "Very low"
        case .lowHZTier: "Low"
        case .normalHZTier: "Normal"
        case .highHZTier: "High"
        case .goodHZTier: "Good"
        case .badHZTier: "Bad"
        case .veryHealthyHZTier: "Very healthy"
        case .healthyHZTier: "Healthy"
        case .veryHighHZTier: "Very high"
        case .aboveNormalHZTier: "Above normal"
        case .elevatedHZTier: "Elevated"
        case .smallHZTier: "Moderate"
        }
    }

    var displayHZName: String {
        switch self {
        case .undefinedHZTier: "无法分档"
        case .veryLowHZTier: "很低"
        case .lowHZTier: "偏低"
        case .normalHZTier: "正常"
        case .highHZTier: "偏高"
        case .goodHZTier: "良好"
        case .badHZTier: "需关注"
        case .veryHealthyHZTier: "非常健康"
        case .healthyHZTier: "健康"
        case .veryHighHZTier: "很高"
        case .aboveNormalHZTier: "略高于正常"
        case .elevatedHZTier: "升高"
        case .smallHZTier: "轻中度"
        }
    }

    var isPositiveHZ: Bool {
        switch self {
        case .normalHZTier, .goodHZTier, .veryHealthyHZTier, .healthyHZTier: true
        default: false
        }
    }
}

struct GradeHZResult: Equatable, Sendable {
    let gradeHZTier: TierHZ
    let gradeHZRange: GradeRangeHZContent?
    let gradeHZIsBelowTable: Bool
}

enum GradeHZEngine {
    static func tableHZ(for metricHZValue: MetricHZ) -> GradeTableHZContent? {
        let keyHZValue: String
        switch metricHZValue {
        case .pulseHZMetric: keyHZValue = "pulse"
        case .sdnnHZMetric: keyHZValue = "sdnn"
        case .hrvHZMetric: keyHZValue = "hrv"
        case .pnn50HZMetric: keyHZValue = "pnn50"
        case .covHZMetric: keyHZValue = "cov"
        case .energyHZMetric: keyHZValue = "energy"
        case .oxygenHZMetric: keyHZValue = "oxygen"
        case .respiratoryHZMetric: keyHZValue = "respiratoryRate"
        case .systemHZMetric: keyHZValue = "systemInteraction"
        case .stressHZMetric: keyHZValue = "stressLevel"
        case .heartScoreHZMetric: keyHZValue = "heartScore"
        case .rmssdHZMetric: keyHZValue = "sdnn"
        case .lfHZMetric, .hfHZMetric, .vlfHZMetric, .stressIndexHZMetric, .bloodPressureHZMetric: keyHZValue = ""
        }
        return ContentHZRepository.gradingHZContent.tablesHZ[keyHZValue]
    }

    static func gradeHZ(metricHZValue: MetricHZ, valueHZValue: Double, profileHZValue: ProfileHZValue) -> GradeHZResult? {
        guard metricHZValue != .bloodPressureHZMetric else { return nil }
        guard let profileHZAge = profileHZValue.profileHZAge else { return nil }
        guard profileHZValue.profileHZSex != .unsetHZValue else { return nil }
        guard let tableHZValue = tableHZ(for: metricHZValue) else { return nil }
        let tierCountHZValue = tableHZValue.gradeTiersHZNames.count
        guard tierCountHZValue > 0 else { return nil }
        guard let rowHZValue = tableHZValue.gradeRowsHZ.first(where: {
            profileHZAge >= $0.gradeHZAgeLower && profileHZAge <= $0.gradeHZAgeUpper
        }) else { return nil }

        let maleHZValue = profileHZValue.profileHZSex.gradingHZIsMale
        let rangesHZValue = maleHZValue ? rowHZValue.gradeHZMale : rowHZValue.gradeHZFemale
        guard rangesHZValue.count == tierCountHZValue else { return nil }

        for indexHZValue in rangesHZValue.indices {
            let rangeHZValue = rangesHZValue[indexHZValue]
            if valueHZValue >= Double(rangeHZValue.gradeHZLower) && valueHZValue <= Double(rangeHZValue.gradeHZUpper) {
                let tierHZValue = TierHZ(tableHZName: tableHZValue.gradeTiersHZNames[indexHZValue]) ?? .undefinedHZTier
                return GradeHZResult(gradeHZTier: tierHZValue, gradeHZRange: rangeHZValue, gradeHZIsBelowTable: false)
            }
        }

        if metricHZValue == .pulseHZMetric, valueHZValue < 30, let lowHZRange = rangesHZValue.first {
            return GradeHZResult(gradeHZTier: .lowHZTier, gradeHZRange: lowHZRange, gradeHZIsBelowTable: true)
        }
        return GradeHZResult(gradeHZTier: .undefinedHZTier, gradeHZRange: nil, gradeHZIsBelowTable: valueHZValue < Double(rangesHZValue.first?.gradeHZLower ?? 0))
    }

    static func gradeHZ(metricHZValue: MetricHZ, measurementHZValue: MeasurementHZRecord, profileHZValue: ProfileHZValue) -> GradeHZResult? {
        switch metricHZValue {
        case .pulseHZMetric: return gradeHZ(metricHZValue: .pulseHZMetric, valueHZValue: measurementHZValue.measurementHZPulse, profileHZValue: profileHZValue)
        case .hrvHZMetric: return gradeHZ(metricHZValue: .hrvHZMetric, valueHZValue: measurementHZValue.measurementHZHRV, profileHZValue: profileHZValue)
        case .rmssdHZMetric: return gradeHZ(metricHZValue: .rmssdHZMetric, valueHZValue: measurementHZValue.measurementHRMSSD, profileHZValue: profileHZValue)
        case .sdnnHZMetric: return gradeHZ(metricHZValue: .sdnnHZMetric, valueHZValue: measurementHZValue.measurementHSDNN, profileHZValue: profileHZValue)
        case .covHZMetric: return gradeHZ(metricHZValue: .covHZMetric, valueHZValue: measurementHZValue.measurementHCOV, profileHZValue: profileHZValue)
        case .pnn50HZMetric: return gradeHZ(metricHZValue: .pnn50HZMetric, valueHZValue: measurementHZValue.measurementHPNN50, profileHZValue: profileHZValue)
        case .lfHZMetric: return nil
        case .hfHZMetric: return nil
        case .vlfHZMetric: return nil
        case .systemHZMetric: return gradeHZ(metricHZValue: .systemHZMetric, valueHZValue: measurementHZValue.measurementHHF, profileHZValue: profileHZValue)
        case .stressIndexHZMetric: return nil
        case .stressHZMetric: return gradeHZ(metricHZValue: .stressHZMetric, valueHZValue: measurementHZValue.measurementHStressLevel, profileHZValue: profileHZValue)
        case .respiratoryHZMetric: return gradeHZ(metricHZValue: .respiratoryHZMetric, valueHZValue: measurementHZValue.measurementHRespiratoryRate, profileHZValue: profileHZValue)
        case .energyHZMetric: return gradeHZ(metricHZValue: .energyHZMetric, valueHZValue: measurementHZValue.measurementHEnergy, profileHZValue: profileHZValue)
        case .heartScoreHZMetric: return gradeHZ(metricHZValue: .heartScoreHZMetric, valueHZValue: measurementHZValue.measurementHHeartScore, profileHZValue: profileHZValue)
        case .bloodPressureHZMetric, .oxygenHZMetric: return nil
        }
    }

    static func bloodPressureGradeHZ(systolicHZValue: Double, profileHZValue: ProfileHZValue) -> GradeHZResult? {
        guard let profileHZAge = profileHZValue.profileHZAge,
              profileHZValue.profileHZSex != .unsetHZValue,
              let tableHZValue = ContentHZRepository.gradingHZContent.tablesHZ["systolic"],
              let rowHZValue = tableHZValue.gradeRowsHZ.first(where: { profileHZAge >= $0.gradeHZAgeLower && profileHZAge <= $0.gradeHZAgeUpper }) else { return nil }
        let rangesHZValue = profileHZValue.profileHZSex.gradingHZIsMale ? rowHZValue.gradeHZMale : rowHZValue.gradeHZFemale
        guard rangesHZValue.count == tableHZValue.gradeTiersHZNames.count else { return nil }
        for indexHZValue in rangesHZValue.indices {
            let rangeHZValue = rangesHZValue[indexHZValue]
            if systolicHZValue >= Double(rangeHZValue.gradeHZLower) && systolicHZValue <= Double(rangeHZValue.gradeHZUpper) {
                return GradeHZResult(
                    gradeHZTier: TierHZ(tableHZName: tableHZValue.gradeTiersHZNames[indexHZValue]) ?? .undefinedHZTier,
                    gradeHZRange: rangeHZValue,
                    gradeHZIsBelowTable: false
                )
            }
        }
        return GradeHZResult(gradeHZTier: .undefinedHZTier, gradeHZRange: nil, gradeHZIsBelowTable: false)
    }

    static func oxygenGradeHZ(valueHZValue: Double, profileHZValue: ProfileHZValue) -> GradeHZResult? {
        gradeHZ(metricHZValue: .oxygenHZMetric, valueHZValue: valueHZValue, profileHZValue: profileHZValue)
    }
}

enum MetricHZ: String, Codable, CaseIterable, Sendable {
    case pulseHZMetric
    case hrvHZMetric
    case rmssdHZMetric
    case sdnnHZMetric
    case covHZMetric
    case pnn50HZMetric
    case lfHZMetric
    case hfHZMetric
    case vlfHZMetric
    case stressIndexHZMetric
    case stressHZMetric
    case systemHZMetric
    case respiratoryHZMetric
    case energyHZMetric
    case heartScoreHZMetric
    case bloodPressureHZMetric
    case oxygenHZMetric

    var displayHZName: String {
        switch self {
        case .pulseHZMetric: "心率"
        case .hrvHZMetric: "HRV"
        case .rmssdHZMetric: "RMSSD"
        case .sdnnHZMetric: "SDNN"
        case .covHZMetric: "CoV"
        case .pnn50HZMetric: "PNN50"
        case .lfHZMetric: "LF"
        case .hfHZMetric: "HF"
        case .vlfHZMetric: "VLF"
        case .stressIndexHZMetric: "应激指数"
        case .stressHZMetric: "压力"
        case .systemHZMetric: "系统互动"
        case .respiratoryHZMetric: "呼吸率"
        case .energyHZMetric: "能量"
        case .heartScoreHZMetric: "心脏评分"
        case .bloodPressureHZMetric: "血压"
        case .oxygenHZMetric: "血氧"
        }
    }

    var displayHEnglish: String {
        switch self {
        case .pulseHZMetric: "Pulse"
        case .hrvHZMetric: "HRV"
        case .rmssdHZMetric: "RMSSD"
        case .sdnnHZMetric: "SDNN"
        case .covHZMetric: "CoV"
        case .pnn50HZMetric: "PNN50"
        case .lfHZMetric: "LF"
        case .hfHZMetric: "HF"
        case .vlfHZMetric: "VLF"
        case .stressIndexHZMetric: "SI"
        case .stressHZMetric: "Stress"
        case .systemHZMetric: "SI"
        case .respiratoryHZMetric: "Respiratory Rate"
        case .energyHZMetric: "Energy"
        case .heartScoreHZMetric: "Score"
        case .bloodPressureHZMetric: "Blood Pressure"
        case .oxygenHZMetric: "Oxygen"
        }
    }

    var unitHZName: String {
        switch self {
        case .pulseHZMetric: "bpm"
        case .hrvHZMetric, .rmssdHZMetric, .sdnnHZMetric: "ms"
        case .covHZMetric, .pnn50HZMetric: "%"
        case .stressHZMetric: ""
        case .systemHZMetric: ""
        case .respiratoryHZMetric: "次/分"
        case .energyHZMetric, .heartScoreHZMetric: ""
        case .bloodPressureHZMetric: "mmHg"
        case .oxygenHZMetric: "%"
        case .lfHZMetric, .hfHZMetric, .vlfHZMetric: "%"
        case .stressIndexHZMetric: ""
        }
    }

    var displayHSymbol: String {
        switch self {
        case .pulseHZMetric: "heart.fill"
        case .hrvHZMetric: "waveform.path.ecg"
        case .rmssdHZMetric: "waveform.path"
        case .sdnnHZMetric: "chart.line.uptrend.xyaxis"
        case .covHZMetric: "percent"
        case .pnn50HZMetric: "number"
        case .lfHZMetric, .hfHZMetric, .vlfHZMetric: "chart.bar.fill"
        case .stressIndexHZMetric: "bolt.fill"
        case .stressHZMetric: "brain.head.profile"
        case .systemHZMetric: "chart.bar.fill"
        case .respiratoryHZMetric: "lungs.fill"
        case .energyHZMetric: "sun.max.fill"
        case .heartScoreHZMetric: "star.fill"
        case .bloodPressureHZMetric: "drop.fill"
        case .oxygenHZMetric: "o2.circle.fill"
        }
    }

    var metricHZIsPremium: Bool {
        switch self {
        case .pulseHZMetric, .hrvHZMetric: false
        default: true
        }
    }

    static let detailHZOrder: [MetricHZ] = [
        .pulseHZMetric, .hrvHZMetric, .rmssdHZMetric, .sdnnHZMetric, .covHZMetric, .pnn50HZMetric,
        .lfHZMetric, .hfHZMetric, .vlfHZMetric, .stressIndexHZMetric, .stressHZMetric, .systemHZMetric,
        .respiratoryHZMetric, .energyHZMetric, .heartScoreHZMetric, .bloodPressureHZMetric, .oxygenHZMetric
    ]
}
