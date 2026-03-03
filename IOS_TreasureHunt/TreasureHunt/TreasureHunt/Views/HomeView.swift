//
//  HomeView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 26.11.2024.
//

 
//
//  HomeView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 26.11.2024.
//
 
 
import Foundation
import SwiftUI
import HealthKit
 
struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject var feedViewModel: FeedViewModel
    @StateObject var homeViewModel: HomeViewModel
    @StateObject var taskViewModel: TaskViewModel

    @StateObject var watchConnector = WatchConnector()
    
    @Environment(\.scenePhase) var scenePhase
    @State private var showAllUsers = false
 
    var body: some View {
        NavigationView {
            ZStack {
                Color.background
                    .ignoresSafeArea()
                VStack(alignment: .center, spacing: 20) {
                    if let nickname = authViewModel.activeUserNickname {
                        Text("Welcome \(nickname)!")
                            .foregroundStyle(Color(hex: "1DFAE2"))
                            .font(.title)
                            .fontWeight(.bold)
                            .padding(.top, 30)
                            .padding(.bottom, 20)
                    }
                    
                    HStack(spacing: 40) {
                        Spacer()
                        ZStack {
                            RoundedRectangle(cornerRadius: 12.0)
                                .fill(Color(hex: "38304B"))
                                .stroke(Color(hex: "1DFAE2"), lineWidth: 2)
                                .frame(width: 125, height: 115)
                            
                            VStack {
                                Image(systemName: "shoeprints.fill")
                                    .foregroundStyle(Color(hex: "1DFAE2"))
                                    .font(.title)
                                Text("\(homeViewModel.steps)")
                                    .foregroundStyle(.white)
                                    .font(.title)
                                    .padding(.top, 5)
                                    .task {
                                        await homeViewModel.requestHealthAuthorization()
                                        await homeViewModel.calculateSteps()
                                    }
                                
                            }
                        }
                        
                        ZStack {
                            RoundedRectangle(cornerRadius: 12.0)
                                .fill(Color(hex: "38304B"))
                                .stroke(Color(hex: "1DFAE2"), lineWidth: 2)
                                .frame(width: 125, height: 115)
                            
                            
                            VStack {
                                Image(systemName: "flame")
                                    .foregroundStyle(Color(hex: "1DFAE2"))
                                    .font(.title)
                                Text("\(taskViewModel.currentStreak)")
                                           .foregroundStyle(.white)
                                           .font(.title)
                                           .padding(.top, 5)
                                           
                            }
                        }
                        Spacer()
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12.0)
                                .fill(Color(hex: "38304B"))
                                .stroke(Color(hex: "1DFAE2"), lineWidth: 2)
                                .frame(width: 290, height: 115)
 
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Daily Task")
                                    .foregroundStyle(Color(hex: "1DFAE2"))
                                    .font(.headline)
 
                                if let dailyTask = taskViewModel.dailyTask {
                                    Text(dailyTask.title)
                                        .foregroundStyle(.white)
                                        .font(.headline)
 
                                    if taskViewModel.isTaskCompleted {
                                        Text("✅ Completed")
                                            .foregroundStyle(.green)
                                            .font(.subheadline)
                                    } else {
                                        Text("❌ Not Completed")
                                            .foregroundStyle(.red)
                                            .font(.subheadline)
                                    }
                                } else {
                                    Text("No daily task available.")
                                        .foregroundStyle(.gray)
                                        .font(.subheadline)
                                }
                            }
                            .padding()
                        }
                    }
 
 
                    VStack {
                        Text("Leader Board")
                            .foregroundStyle(Color(hex: "1DFAE2"))
                            .font(.title2)
                            .padding(.top, 20)
                    Spacer()
                        VStack {
                            HStack(spacing: 20) {
                                
                                ForEach(homeViewModel.users.prefix(3)) { user in
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 25.0)
                                            .stroke(Color(hex: "1DFAE2"), lineWidth: 3)
                                            .fill(Color(hex: "38304B"))
                                            .frame(width: 100, height: 100)

                                        VStack {
                                            ZStack {
                                                if let base64 = user.profileImageBase64,
                                                   let data = Data(base64Encoded: base64),
                                                   let uiImage = UIImage(data: data) {
                                                    Image(uiImage: uiImage)
                                                        .resizable()
                                                        .scaledToFill()
                                                } else {
                                                    Image(systemName: "person.circle.fill")
                                                        .resizable()
                                                        .scaledToFit()
                                                        .foregroundStyle(Color(hex: "1DFAE2"))
                                                }
                                            }
                                            .frame(width: 60, height: 60)
                                            .clipShape(Circle())
                                            .background(Circle().fill(Color.background))
                                            .shadow(color: Color.black.opacity(0.3), radius: 4, x: 0, y: 4)
                                            .offset(y: -30)

                                            Text(user.nickname)
                                                .foregroundStyle(.white)
                                                .font(.headline)
                                                .multilineTextAlignment(.center)
                                                .offset(y: -30)

                                            Text("\(user.steps)")
                                                .foregroundStyle(.white)
                                                .font(.caption)
                                                .multilineTextAlignment(.center)
                                                .offset(y: -30)
                                        }
                                    }

                                }
                            }
                            Button(action: {
                                showAllUsers = true
                            }) {
                                    Image(systemName: "chevron.down")
                                        .foregroundStyle(Color(hex: "1DFAE2"))
                                        .offset(y: 10)
                            }
                            .padding(.top, 10)
                            .sheet(isPresented: $showAllUsers) {
                                UsersList(homeViewModel: homeViewModel)
                            }
                        }
 
 
                        Spacer()
                    }
 
                    Spacer()
                }
            }
        }
        .onChange(of: scenePhase) { newPhase in
            switch newPhase {
            case .active:
                Task {
                    await homeViewModel.updateUserSteps()
                    if let user = authViewModel.activeUser {
                        taskViewModel.checkDailyTask(steps: homeViewModel.steps, for: user)
                    }
                }
            default:
                break
            }
        }
        .onAppear {
            Task {
                await authViewModel.fetchCurrentUser()
                
                homeViewModel.fetchUsers()
                
                
                if let user = authViewModel.activeUser {
                    taskViewModel.selectDailyTask(for: user)
                    taskViewModel.checkDailyTask(steps: homeViewModel.steps, for: user)
                    watchConnector.sendUser(user, steps: homeViewModel.steps)
                    
                    try await homeViewModel.fetchUserTreasures(userId: user.id ?? "sfs")
                    
                    taskViewModel.fetchTaskStats(for: user)
                }
            }
            
            Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { _ in
                if let user = authViewModel.activeUser {
                    watchConnector.sendUser(user, steps: homeViewModel.steps)
                    print("pocet itemov home view \(user.items.count)")
                }
            }
        }
    }
}
