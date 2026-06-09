//
//  MatchMate1App.swift
//  MatchMate1
//
//  Created by Jayam Verma on 09/06/26.
//

import SwiftUI

@main
struct MatchMate1App: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
