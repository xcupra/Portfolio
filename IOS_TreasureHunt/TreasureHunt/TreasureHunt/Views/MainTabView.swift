//
//  MainTabView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 24.01.2025.
//

import Foundation
import SwiftUI

struct MainTabView: View {
    @StateObject var authViewModel: AuthViewModel
    @StateObject private var feedViewModel = FeedViewModel()
    @StateObject private var homeViewModel = HomeViewModel()
    @StateObject private var mapViewModel = MapViewModel()
    @StateObject private var taskViewModel = TaskViewModel()
    @StateObject private var rewardViewModel = RewardViewModel()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(feedViewModel: feedViewModel, homeViewModel: homeViewModel, taskViewModel: taskViewModel)
                .tabItem {
                    VStack {
                        Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                        Text("Home")
                    }
                }
                .tag(0)
            
            MapView(mapViewModel: mapViewModel)
                .tabItem {
                    VStack {
                        Image(systemName: selectedTab == 3 ? "map.fill" : "map")
                        Text("Map")
                    }
                }
                .tag(1)
                .background(Color.secondary.ignoresSafeArea())

            FeedView(authViewModel: authViewModel, feedViewModel: feedViewModel)
                .tabItem {
                    VStack {
                        Image(systemName: selectedTab == 1 ? "list.bullet.rectangle.fill" : "list.bullet.rectangle")
                        Text("Feed")
                    }
                }
                .tag(2)
            
            //ProfileView
            ProfileView(authViewModel: authViewModel, rewardViewModel: rewardViewModel)
                .tabItem {
                    VStack {
                        Image(systemName: selectedTab == 2 ? "person.circle.fill" : "person.circle")
                        Text("Profile")
                    }
                }
                .tag(3)
        }
        .background(.secondary)
        .accentColor(.primary)
        .onAppear {
            setupTabBarAppearance()
        }
    }
}

private func setupTabBarAppearance() {
    let appearance = UITabBarAppearance()
    appearance.configureWithOpaqueBackground()
    appearance.backgroundColor = UIColor(Color.secondary)
        
    UITabBar.appearance().standardAppearance = appearance
        
    if #available(iOS 15.0, *) {
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
