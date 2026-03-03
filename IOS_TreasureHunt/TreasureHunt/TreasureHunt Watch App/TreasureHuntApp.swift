//
//  TreasureHuntApp.swift
//  TreasureHunt Watch App
//
//  Created by Adam Michenka on 26.11.2024.
//

import SwiftUI


@main
struct TreasureHunt_Watch_AppApp: App {
    private var coreDataController = CoreDataController()
    var body: some Scene {
        WindowGroup {
            ContentView(userViewModel: UserViewModel(context: coreDataController.container.viewContext))
        }
    }
}
