//
//  RewardsView.swift
//  TreasureHunt Watch App
//
//  Created by Kristián Cupra on 29.01.2025.
//

import Foundation
import SwiftUI

struct RewardsView: View {
    let rewards: [Reward]
    
    let columns = [
        GridItem(.adaptive(minimum: 70, maximum: 70), spacing: 10)
    ]
    
    // Add computed property for sorted rewards
    private var sortedRewards: [Reward] {
        rewards.sorted { first, second in
            if first.condition.value == second.condition.value {
                // If values are equal, sort by title alphabetically
                return first.title < second.title
            }
            // Sort by value in descending order
            return first.condition.value > second.condition.value
        }
    }
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 15) {
                Text("Obtained rewards")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(hex: "1DFAE2"))
                
                if !rewards.isEmpty {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 10) {
                            // Use sortedRewards instead of rewards
                            ForEach(sortedRewards) { reward in
                                NavigationLink(destination: RewardDetailView(reward: reward)) {
                                    VStack {
                                        Image(systemName: "trophy.fill")
                                            .font(.system(size: 20))
                                            .foregroundColor(Color(hex: "1DFAE2"))
                                        
                                        Text(reward.title)
                                            .font(.system(size: 12))
                                            .foregroundColor(.white)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.center)
                                    }
                                    .frame(width: 70, height: 70)
                                    .background(Color(hex: "38304B"))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color(hex: "1DFAE2"), lineWidth: 1)
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, 5)
                    }
                } else {
                    Spacer()
                    Text("You have no rewards yet!")
                        .foregroundColor(.gray)
                        .font(.system(size: 14))
                        .multilineTextAlignment(.center)
                    Spacer()
                }
            }
            .padding(.top, 10)
        }
    }
}

// You'll also need a RewardDetailView for the Watch app:
struct RewardDetailView: View {
    let reward: Reward
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(reward.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(hex: "1DFAE2"))
                
                Text(reward.description)
                    .font(.system(size: 14))
                    .foregroundColor(.white)
                
                Text("Condition: \(reward.condition.type)")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                
                Text("Value: \(reward.condition.value)")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .background(Color.black)
    }
}
