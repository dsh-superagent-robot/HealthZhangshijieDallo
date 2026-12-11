// Architecture: FunctionalCoreShell
// Layer: Application

import Foundation

enum RecordsHZAssembly {
    static func makeHZFeature() -> any FeatureHZAPI {
        let fileHZURL = recordsFileHZURL()
        if ProcessInfo.processInfo.arguments.contains("-HZUITestReset") {
            try? FileManager.default.removeItem(at: fileHZURL)
        }
        return makeHZFeature(dataHZRepository: FileHZStorage(fileHZURL: fileHZURL))
    }

    static func makeHZFeature(fileHZURL: URL) -> any FeatureHZAPI {
        makeHZFeature(dataHZRepository: FileHZStorage(fileHZURL: fileHZURL))
    }

    static func makeHZFeature(dataHZRepository: any RecordsHZRepository) -> any FeatureHZAPI {
        RecordsHZFeature(dataHZRepository: dataHZRepository)
    }

    static func recordsFileHZURL() -> URL {
        let baseHZValue = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let identityHZValue = Bundle.main.bundleIdentifier ?? "HealthZhangshijieDallo"
        return baseHZValue
            .appendingPathComponent(identityHZValue, isDirectory: true)
            .appendingPathComponent("plan-m-records.json")
    }
}
