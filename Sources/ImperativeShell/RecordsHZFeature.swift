// Architecture: FunctionalCoreShell
// Layer: ImperativeShell

import Foundation

struct RecordsHZFeature: FeatureHZAPI {
    let dataHZRepository: any RecordsHZRepository

    func loadHZSnapshot() async throws -> RecordsHZSnapshot {
        try await dataHZRepository.loadHZSnapshot()
    }

    func applyHZEdit(_ commandHZValue: RecordsHZChange) async throws -> RecordsHZSnapshot {
        let currentHZValue = try await dataHZRepository.loadHZSnapshot()
        switch try FunctionalHZCore.planHZValue(commandHZValue, fromHZSource: currentHZValue) {
        case .commitHZChange(let candidateHZValue, let expectedHZRevision):
            return try await dataHZRepository.commitHZChange(candidateHZValue, expectedHZRevision: expectedHZRevision)
        }
    }
}
