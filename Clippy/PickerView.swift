import SwiftUI

struct PickerView: View {
    @ObservedObject var watcher: ClipboardWatcher
    let onPick: (ClipItem) -> Void
    let onCancel: () -> Void

    @State private var search = ""
    @State private var selection: ClipItem.ID?
    @State private var scrollTarget: ClipItem.ID?   // set only by keyboard moves
    @FocusState private var searchFocused: Bool

    private let cornerRadius = PanelStyle.cornerRadius   // same as the window clip

    private var filtered: [ClipItem] {
        search.isEmpty
            ? watcher.history
            : watcher.history.filter { $0.title.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        // Filter once per render and share the result with the list.
        let items = filtered

        VStack(spacing: 8) {
            searchField
            itemList(items)
        }
        .padding(10)
        .frame(width: 320, height: 400)
        // The whole popup is one Liquid Glass sheet with rounded corners.
        .glassEffect(.regular, in: .rect(cornerRadius: cornerRadius, style: .continuous))
        .onAppear {
            searchFocused = true
            selection = filtered.first?.id
        }
        .onChange(of: search) {
            selection = filtered.first?.id
        }
    }

    // MARK: - Search field

    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search", text: $search)
                .textFieldStyle(.plain)
                .focused($searchFocused)
                .onSubmit(pickSelected)          // Return key
                .onKeyPress(.downArrow) { move(by: 1); return .handled }
                .onKeyPress(.upArrow)   { move(by: -1); return .handled }
                .onKeyPress(.escape)    { onCancel(); return .handled }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.quaternary.opacity(0.6), in: .capsule)
    }

    // MARK: - List of items

    private func itemList(_ items: [ClipItem]) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 2) {
                    ForEach(items) { item in
                        row(for: item)
                            .id(item.id)
                    }
                }
            }
            .scrollIndicators(.never)
            // Keep the keyboard selection visible while arrowing through the list.
            // (Hover selection doesn't scroll, so the list doesn't jump under the mouse.)
            .onChange(of: scrollTarget) { _, newValue in
                guard let newValue else { return }
                proxy.scrollTo(newValue)
            }
            .overlay {
                if items.isEmpty {
                    ContentUnavailableView(
                        search.isEmpty ? "Nothing Copied Yet" : "No Matches",
                        systemImage: "doc.on.clipboard"
                    )
                }
            }
        }
    }

    private func row(for item: ClipItem) -> some View {
        let isSelected = item.id == selection

        return HStack(spacing: 10) {
            icon(for: item)
            Text(item.title)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background {
            // Selected row gets a tinted, rounded highlight on top of the glass.
            if isSelected {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.accentColor.opacity(0.35))
            }
        }
        .contentShape(.rect)
        .onTapGesture { onPick(item) }              // single click pastes immediately
        .onHover { hovering in                      // mouse hover moves the highlight
            if hovering { selection = item.id }
        }
    }

    @ViewBuilder
    private func icon(for item: ClipItem) -> some View {
        if let image = item.thumbnail {
            Image(nsImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 22, height: 22)
                .clipShape(.rect(cornerRadius: 5))
        } else {
            Image(systemName: item.data(for: .fileURL) != nil ? "doc" : "text.alignleft")
                .foregroundStyle(.secondary)
                .frame(width: 22, height: 22)
        }
    }

    // MARK: - Keyboard helpers

    private func move(by offset: Int) {
        guard !filtered.isEmpty else { return }
        let current = filtered.firstIndex { $0.id == selection } ?? -1
        let next = min(max(current + offset, 0), filtered.count - 1)
        selection = filtered[next].id
        scrollTarget = selection
    }

    private func pickSelected() {
        if let item = filtered.first(where: { $0.id == selection }) {
            onPick(item)
        }
    }
}
