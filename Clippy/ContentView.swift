//
//  ContentView.swift
//  Clippy
//
//  Created by Aryan Gupta on 07/11/26.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var watcher: ClipboardWatcher

    var body: some View {
        List(watcher.history) { item in
            Button {
                watcher.copy(item)
            } label: {
                Text(item.title)
                    .lineLimit(1)
            }
            .buttonStyle(.plain)
        }
        .frame(minWidth: 300, minHeight: 400)
    }
}

#Preview {
    ContentView()
        .environmentObject(ClipboardWatcher())
}
