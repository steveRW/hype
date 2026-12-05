import Foundation
import HypeCore

/// The existing FileDocument read/write contract, shared with the AppKit
/// hosting boundary. No changes to the on-disk package or import rules.
enum HypeDocumentFileCodec {
    static func read(_ file: FileWrapper) throws -> HypeDocument {
        if file.isDirectory {
            return try HypeSQLiteStackStore().load(from: file)
        }

        guard let data = file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        guard StackImportRuntime.isAvailable else {
            let status = StackImportRuntime.status
            throw HyperCardImportError.stackimportUnavailable(status.detail ?? status.aboutLine)
        }
        return try StackImportCImporter().importStack(
            data: data,
            sourceFileName: file.preferredFilename
        ).document
    }

    static func write(_ document: HypeDocument) throws -> FileWrapper {
        try HypeSQLiteStackStore().fileWrapper(for: document)
    }
}
