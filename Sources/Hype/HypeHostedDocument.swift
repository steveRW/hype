import AppKit
import Foundation
import HypeCore

/// A single document's value snapshot, protected independently of AppKit's
/// UI actor because NSDocument's file callbacks may run off the main thread.
/// HypeDocument is Sendable; no live UI/runtime objects enter this store.
private final class HostedDocumentSnapshot: @unchecked Sendable {
    private let lock = NSLock()
    private var value = HypeDocument.newDocument()

    func read() -> HypeDocument {
        lock.withLock { value }
    }

    func replace(with document: HypeDocument) {
        lock.withLock { value = document }
    }
}

/// Stage one of the hosted document boundary. Not yet registered with a
/// document controller or exposed to a host. The standalone DocumentGroup
/// uses the same codec. UI binding, undo and dirty-state coordination,
/// reversion, registration and close/quit are a separate qualification stage.
@MainActor
final class HypeHostedDocument: NSDocument {
    private nonisolated let snapshot = HostedDocumentSnapshot()

    override class var autosavesInPlace: Bool { true }

    nonisolated override func read(from fileWrapper: FileWrapper, ofType typeName: String) throws {
        // Decode first: a corrupt read must leave the current value untouched.
        let decoded = try HypeDocumentFileCodec.read(fileWrapper)
        snapshot.replace(with: decoded)
    }

    nonisolated override func fileWrapper(ofType typeName: String) throws -> FileWrapper {
        try HypeDocumentFileCodec.write(snapshot.read())
    }

    var documentValue: HypeDocument { snapshot.read() }
}
