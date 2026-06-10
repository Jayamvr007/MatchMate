import SwiftUI

@main
struct MatchMateApp: App {

    let persistenceController = CoreDataManager.shared

    var body: some Scene {
        WindowGroup {
            MatchListView()
                .environment(\.managedObjectContext, persistenceController.context)
        }
    }
}
