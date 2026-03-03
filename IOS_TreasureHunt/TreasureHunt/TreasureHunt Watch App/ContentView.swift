//
//  ContentView.swift
//  TreasureHunt Watch App
//
//  Created by Adam Michenka on 26.11.2024.
//

import SwiftUI

struct ContentView: View {
    @StateObject var userViewModel: UserViewModel // ViewModel pre Core Data

    var body: some View {
        WatchMainScreen(userViewModel: userViewModel, connector: PhoneConnector(userViewModel: userViewModel))
        
    }
}
