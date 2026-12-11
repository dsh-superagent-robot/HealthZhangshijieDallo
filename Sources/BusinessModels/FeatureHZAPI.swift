// Architecture: FunctionalCoreShell
// Layer: Domain

import Foundation

protocol FeatureHZAPI: Sendable {
    func loadHZSnapshot() async throws -> RecordsHZSnapshot
    func applyHZEdit(_ commandHZValue: RecordsHZChange) async throws -> RecordsHZSnapshot
}
