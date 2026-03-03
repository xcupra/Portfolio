//
//  RewardsView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 26.01.2025.
//
 
import SwiftUI
 
struct RewardsView: View {
    @ObservedObject var authViewModel: AuthViewModel
    
    let columns = [
        GridItem(.adaptive(minimum: 125, maximum: 125), spacing: 20)
    ]
    
    var body: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                
                if let rewards = authViewModel.activeUser?.rewards, !rewards.isEmpty {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(rewards) { reward in
                                NavigationLink(destination: RewardDetailView(reward: reward)) {
                                    ProfileButton(
                                        iconName: "trophy.fill",
                                        title: reward.title
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                } else {
                    Spacer()
                    Text("You have no rewards yet!")
                        .foregroundColor(.gray)
                        .font(.headline)
                        .padding(.top, 50)
                    Spacer()
                }
            }
            .padding(.top, 30)
            .padding(.horizontal, 20)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Obtained rewards")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
    }
}
