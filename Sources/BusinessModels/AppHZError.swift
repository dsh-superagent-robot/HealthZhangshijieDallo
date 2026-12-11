// Architecture: FunctionalCoreShell
// Layer: Domain

import Foundation

enum AppHZError: Error, LocalizedError, Equatable {
    case emptyHZName
    case duplicateHZID
    case notHZFound
    case conflictHZValue
    case corruptHZData
    case operationHZBusy
    case invalidHZProfile
    case invalidHZMeasurement
    case storageHZFailure(String)
    case cameraHZUnavailable
    case cameraHZPermissionDenied
    case purchaseHZFailure(String)

    var errorDescription: String? {
        switch self {
        case .emptyHZName: "请填写名称"
        case .duplicateHZID: "数据标识重复"
        case .notHZFound: "记录已不存在"
        case .conflictHZValue: "数据已更新，请刷新后重试"
        case .corruptHZData: "无法读取保存的数据"
        case .operationHZBusy: "操作进行中，请稍后重试"
        case .invalidHZProfile: "请检查个人资料是否完整、数值是否合理"
        case .invalidHZMeasurement: "测量结果无效，请重新测量"
        case .storageHZFailure(let detail): "保存失败：\(detail)"
        case .cameraHZUnavailable: "当前设备无法使用相机测量"
        case .cameraHZPermissionDenied: "相机权限未开启"
        case .purchaseHZFailure(let detail): "购买失败：\(detail)"
        }
    }
}
