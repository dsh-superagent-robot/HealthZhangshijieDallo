// Architecture: FunctionalCoreShell
// Layer: Domain

import Foundation

enum TierCopyHZ {
    static let copyHZDictionary: [String: String] = [
        "_Low Pulse": "心率偏低",
        "_Normal Pulse": "心率正常",
        "_High Pulse": "心率偏高",
        "_Very low HRV": "HRV 很低",
        "_Low HRV": "HRV 偏低",
        "_Normal HRV": "HRV 正常",
        "_Very healthy HRV": "HRV 非常健康",
        "_Healthy HRV": "HRV 健康",
        "_High HRV": "HRV 偏高",
        "_Very low SDNN": "SDNN 很低",
        "_Low SDNN": "SDNN 偏低",
        "_Normal SDNN": "SDNN 正常",
        "_Very healthy SDNN": "SDNN 非常健康",
        "_Healthy SDNN": "SDNN 健康",
        "_High SDNN": "SDNN 偏高",
        "_Low PNN50": "PNN50 偏低",
        "_Normal PNN50": "PNN50 正常",
        "_High PNN50": "PNN50 偏高",
        "_Very high PNN50": "PNN50 很高",
        "_Low CoV": "CoV 偏低",
        "_Normal CoV": "CoV 正常",
        "_Very healthy CoV": "CoV 非常健康",
        "_Healthy CoV": "CoV 健康",
        "_High CoV": "CoV 偏高",
        "_Low Energy": "能量偏低",
        "_Normal Energy": "能量正常",
        "_High Energy": "能量充足",
        "_Low Oxygen": "血氧偏低",
        "_Normal Oxygen": "血氧正常",
        "_Low Respiratory Rate": "呼吸率偏低",
        "_Normal Respiratory Rate": "呼吸率正常",
        "_High Respiratory Rate": "呼吸率偏高",
        "_Very High Respiratory rate": "呼吸率很高",
        "_Low SI": "系统互动偏低",
        "_Normal SI": "系统互动正常",
        "_High SI": "系统互动偏高",
        "_Low Stress": "压力偏低",
        "_Small Stress": "压力适中",
        "_High Stress": "压力偏高",
        "_Moderate Stress": "压力适中",
        "_Bad Score": "心脏评分需关注",
        "_Normal Score": "心脏评分正常",
        "_Good Score": "心脏评分良好",
        "_Excellent Score": "心脏评分优秀",
        "_Low RMSSD": "RMSSD 偏低",
        "_Normal RMSSD": "RMSSD 正常",
        "_High RMSSD": "RMSSD 偏高",
        "_Excellent RMSSD": "RMSSD 优秀",
        "_Normal Blood Pressure": "血压正常",
        "_Above normal Blood Pressure": "血压略高于正常",
        "_Elevated Blood Pressure": "血压升高",
        "_High Blood Pressure": "血压偏高",
        "_Very high Blood Pressure": "血压很高"
    ]

    static func copyHZ(tierHZValue: TierHZ, metricHZValue: MetricHZ) -> String {
        let keyHZValue = "_\(tierHZValue.displayHZEnglish) \(metricHZValue.displayHEnglish)"
        return copyHZDictionary[keyHZValue] ?? tierHZValue.displayHZName
    }

    static func bloodPressureCopyHZ(systolicHZValue: Double, diastolicHZValue: Double, profileHZValue: ProfileHZValue) -> String {
        guard let gradeHZValue = GradeHZEngine.bloodPressureGradeHZ(systolicHZValue: systolicHZValue, profileHZValue: profileHZValue) else {
            return "血压无法分档"
        }
        return copyHZ(tierHZValue: gradeHZValue.gradeHZTier, metricHZValue: .bloodPressureHZMetric)
    }

    static func normalRangeHZ(for metricHZValue: MetricHZ, profileHZValue: ProfileHZValue) -> String {
        guard let tableHZValue = GradeHZEngine.tableHZ(for: metricHZValue),
              let ageHZValue = profileHZValue.profileHZAge,
              profileHZValue.profileHZSex != .unsetHZValue,
              let rowHZValue = tableHZValue.gradeRowsHZ.first(where: { ageHZValue >= $0.gradeHZAgeLower && ageHZValue <= $0.gradeHZAgeUpper }) else {
            return "——"
        }
        let rangesHZValue = profileHZValue.profileHZSex.gradingHZIsMale ? rowHZValue.gradeHZMale : rowHZValue.gradeHZFemale
        guard let normalIndexHZValue = tableHZValue.gradeTiersHZNames.firstIndex(of: "normal"),
              normalIndexHZValue < rangesHZValue.count else { return "——" }
        let normalHZValue = rangesHZValue[normalIndexHZValue]
        return "\(normalHZValue.gradeHZLower)–\(normalHZValue.gradeHZUpper) \(metricHZValue.unitHZName)"
    }
}
