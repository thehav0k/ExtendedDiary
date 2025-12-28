//
//  DiaryApp.swift
//  Diary
//
//  Created by Md. Asif Khan on 28/12/25.
//

import SwiftUI

@main
struct DiaryApp: App {
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
        .commands {
            CommandGroup(after: .newItem) {
                Button("New Entry") {
                    // Will be handled by ContentView
                }
                .keyboardShortcut("n", modifiers: .command)
            }
        }
    }
}
