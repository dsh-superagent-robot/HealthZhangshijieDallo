// Architecture: FunctionalCoreShell
// Layer: Domain

import Foundation

enum SaveHZEffect: Equatable, Sendable {
    case commitHZChange(candidateHZValue: RecordsHZSnapshot, expectedHZRevision: Int)
}
