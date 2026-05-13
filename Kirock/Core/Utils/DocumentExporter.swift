import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ExportedFile: Identifiable, Equatable {
    let id = UUID()
    let url: URL
}

struct DocumentExporter: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forExporting: [url], asCopy: true)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator: NSObject, UIDocumentPickerDelegate {}
}

struct DocumentImporter: UIViewControllerRepresentable {
    let onImport: (URL) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(
            forOpeningContentTypes: readableTypes,
            asCopy: true
        )
        picker.allowsMultipleSelection = false
        picker.delegate = context.coordinator
        return picker
    }

    private var readableTypes: [UTType] {
        var types: [UTType] = [.plainText, .text, .commaSeparatedText]
        if let csv = UTType(filenameExtension: "csv") {
            types.append(csv)
        }
        if let txt = UTType(filenameExtension: "txt") {
            types.append(txt)
        }
        return types
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onImport: onImport)
    }

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        private let onImport: (URL) -> Void

        init(onImport: @escaping (URL) -> Void) {
            self.onImport = onImport
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else {
                return
            }

            onImport(url)
        }
    }
}
