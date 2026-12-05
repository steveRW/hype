import Foundation
import AppKit
import Testing
@testable import Hype
import HypeCore

@MainActor
@Suite("Hosted document package boundary")
struct HostedDocumentBoundaryTests {
    @Test("Native document reads and writes the same self-contained package as the shared codec")
    func packageRoundTrip() throws {
        var source = HypeDocument.newDocument()
        source.stack.name = "Native fixture"
        source.scriptGlobals["sessionOnly"] = "not persisted"

        let native = HypeHostedDocument()
        try native.read(from: HypeDocumentFileCodec.write(source), ofType: "com.hype.stack")
        #expect(native.documentValue.stack.id == source.stack.id)
        #expect(native.documentValue.stack.name == "Native fixture")
        #expect(native.documentValue.cards.map(\.id) == source.cards.map(\.id))

        let output = try native.fileWrapper(ofType: "com.hype.stack")
        let decoded = try HypeDocumentFileCodec.read(output)
        #expect(decoded.stack.id == source.stack.id)
        #expect(decoded.stack.name == "Native fixture")
        #expect(decoded.cards.map(\.id) == source.cards.map(\.id))
        #expect(decoded.scriptGlobals["sessionOnly"] == nil)
    }

    @Test("Separate native documents retain separate stack identity")
    func independentDocuments() throws {
        var first = HypeDocument.newDocument()
        first.stack.name = "First fixture"
        var second = HypeDocument.newDocument()
        second.stack.name = "Second fixture"
        let a = HypeHostedDocument()
        let b = HypeHostedDocument()
        try a.read(from: HypeDocumentFileCodec.write(first), ofType: "com.hype.stack")
        try b.read(from: HypeDocumentFileCodec.write(second), ofType: "com.hype.stack")
        #expect(a.documentValue.stack.id != b.documentValue.stack.id)
        #expect(a.documentValue.stack.name == "First fixture")
        #expect(b.documentValue.stack.name == "Second fixture")
    }

    @Test("Failed package read preserves the current document")
    func failedReadPreservesValue() throws {
        let native = HypeHostedDocument()
        let previous = native.documentValue
        let malformed = FileWrapper(directoryWithFileWrappers: [:])
        #expect(throws: (any Error).self) {
            try native.read(from: malformed, ofType: "com.hype.stack")
        }
        #expect(native.documentValue.stack.id == previous.stack.id)
        #expect(native.documentValue.stack.name == previous.stack.name)
    }
}
