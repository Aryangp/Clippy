import AppKit

// A simple copy of ClipItem that can be saved to disk.
struct SavedContent: Codable {
    let type: String      // NSPasteboard.PasteboardType's rawValue
    let data: Data
}

struct SavedItem: Codable {
    let contents: [SavedContent]
    let sourceApp: String?
    let date: Date
}

struct HistoryStore {
    private let fileURL: URL = {
        let folder = URL.applicationSupportDirectory.appending(path: "Clippy")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appending(path: "history.json")
    }()

    func save(_ items: [ClipItem]) {
        do {
            let data = try JSONEncoder().encode(items.map(SavedItem.init))
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("Failed to save history: \(error)")
        }
    }

    func load() -> [ClipItem] {
        guard let data = try? Data(contentsOf: fileURL),
              let saved = try? JSONDecoder().decode([SavedItem].self, from: data)
        else { return [] }
        return saved.map(ClipItem.init)
    }
}

// MARK: - Converting between ClipItem and SavedItem

extension SavedItem {
    init(_ item: ClipItem) {
        contents = item.contents.map { SavedContent(type: $0.type.rawValue, data: $0.data) }
        sourceApp = item.sourceApp
        date = item.date
    }
}

extension ClipItem {
    init(_ saved: SavedItem) {
        self.init(
            contents: saved.contents.map {
                ClipContent(type: NSPasteboard.PasteboardType($0.type), data: $0.data)
            },
            sourceApp: saved.sourceApp,
            date: saved.date
        )
    }
}
