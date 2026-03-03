//
//  RewardsView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 26.01.2025.
//
 
import Foundation
import SwiftUI
 
struct RewardsView: View {
    @ObservedObject var authViewModel: AuthViewModel
 
    var body: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()
 
            VStack(alignment: .leading, spacing: 20) {
                Text("Your Rewards")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top)
 
                ScrollView {
                    VStack(spacing: 16) {
                        if let rewards = authViewModel.activeUser?.rewards, !rewards.isEmpty {
                            ForEach(rewards) { reward in
                                RewardCardView(reward: reward)
                            }
                        } else {
                            Text("You have no rewards yet!")
                                .foregroundColor(.gray)
                                .font(.headline)
                                .padding(.top, 50)
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding()
        }
    }
}
 
struct RewardCardView: View {
    let reward: Reward
 
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(reward.title)
                .font(.headline)
                .foregroundColor(.white)
 
            Text(reward.description)
                .font(.subheadline)
                .foregroundColor(.gray)
 
            HStack {
                Text("Condition: \(reward.condition.type.capitalized) - \(reward.condition.value)")
                    .font(.caption)
                    .foregroundColor(.primary)
 
                Spacer()
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.secondary)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primary, lineWidth: 2)
        )
    }
}

