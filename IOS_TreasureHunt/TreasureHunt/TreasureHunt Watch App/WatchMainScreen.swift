//
//  WatchMainScreen.swift
//  TreasureHunt Watch App
//
//  Created by Kristián Cupra on 29.01.2025.
//

import SwiftUI


struct WatchMainScreen: View {
    @StateObject var userViewModel: UserViewModel
    @StateObject var connector: PhoneConnector
    @State private var showRewards = false
    @State private var showItems = false
    
    private func getProgressColor(_ steps: Int64) -> Color {
        return steps >= 10000 ? .green : .red
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 15) {
                if let userEntity = userViewModel.userEntity {
                    // User Info
                    VStack(spacing: 5) {
                        Text(userEntity.nickname ?? "Unknown")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundColor(Color(hex: "1DFAE2"))
                        
                        Text("Role: \(userEntity.role?.capitalized ?? "Unknown")")
                            .font(.system(size: 17))
                            .foregroundColor(.gray)
                    }
                    
                    // Main Content
                    HStack(spacing: 25) {
                        // Items Icon
                        ZStack {
                            Circle()
                                .fill(Color(hex: "1DFAE2").opacity(0.2))
                                .frame(width: 45, height: 45)
                            Image(systemName: "cube.box.fill")
                                .font(.system(size: 22))
                                .foregroundColor(Color(hex: "1DFAE2"))
                        }
                        .offset(x:20,y: 40)
                        .onTapGesture {
                            showItems = true
                        }
                        .sheet(isPresented: $showItems) {
                            if let items = userViewModel.getItems() {
                                ItemsView(items: items)
                            }
                        }
                        
                        // Steps Circle with Progress
                        ZStack {
                            // Background circle
                            Circle()
                                .stroke(Color.gray.opacity(0.3), lineWidth: 10)
                                .frame(width: 90, height: 85)
                            
                            // Progress circle
                            Circle()
                                .trim(from: 0.0, to: min(CGFloat(userEntity.stepsTaken) / 10000, 1.0))
                                .stroke(
                                    getProgressColor(userEntity.steps),
                                    style: StrokeStyle(
                                        lineWidth: 10,
                                        lineCap: .round
                                    )
                                )
                                .rotationEffect(Angle(degrees: -90))
                                .frame(width: 85, height: 85)
                                .animation(.easeInOut, value: userEntity.steps)
                            
                            // Steps counter
                            VStack(spacing: 2) {
                                Text("\(userEntity.stepsTaken)")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.white)
                                
                                Text("Steps")
                                    .font(.system(size: 15))
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        // Rewards Icon
                        ZStack {
                            Circle()
                                .fill(Color(hex: "1DFAE2").opacity(0.2))
                                .frame(width: 45, height: 45)
                            Image(systemName: "trophy.fill")
                                .font(.system(size: 22))
                                .foregroundColor(Color(hex: "1DFAE2"))
                        }
                        .onTapGesture {
                            showRewards = true
                        }
                        .offset(x:-20,y: 40)
                        .sheet(isPresented: $showRewards) {
                            if let rewards = userViewModel.getRewards() {
                                RewardsView(rewards: rewards)
                            }
                        }
                    }
                    .padding(.top, 5)
                    
                    // Stats below the circle
                    HStack(spacing: 30) {
                        VStack(spacing: 5) {
                            Text("Total Steps")
                                .font(.system(size: 15))
                                .foregroundColor(.gray)
                            
                            Text("\(userEntity.steps)")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color(hex: "1DFAE2"))
                        }
                        
                        VStack(spacing: 5) {
                            Text("Current XP")
                                .font(.system(size: 15))
                                .foregroundColor(.gray)
                            
                            Text("\(userEntity.currentXp)")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color(hex: "1DFAE2"))
                        }
                    }
                    .padding(.top, 10)
                    
                } else {
                    Text("No user data available")
                        .font(.headline)
                        .foregroundColor(.red)
                }
            }
            .offset(y:-20)
            .padding()
        }
        .background(Color.black.ignoresSafeArea())
        .onAppear {
            userViewModel.loadUserFromConnectorOrCoreData(connector: connector)
        }
    }
}
