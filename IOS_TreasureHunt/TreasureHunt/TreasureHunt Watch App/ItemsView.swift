//
//  ItemsView.swift
//  TreasureHunt Watch App
//
//  Created by Kristián Cupra on 29.01.2025.
//

import SwiftUI

struct ItemsView: View {
    let items: [Treasure]
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    Text("Items")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color(hex: "1DFAE2"))
                        .padding(.horizontal)
                    
                    if items.isEmpty {
                        Text("No items collected")
                            .font(.footnote)
                            .foregroundColor(.gray)
                            .padding(.horizontal)
                    } else {
                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 2),
                            spacing: 15
                        ) {
                            ForEach(items) { item in
                                WatchTreasureItemView(treasure: item)
                                    .frame(height: 120)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
        }
    }
}

struct WatchTreasureItemView: View {
    let treasure: Treasure
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 0) {
            Circle()
                .fill(treasure.rarity.circleColor.opacity(0.2))
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(treasure.rarity.circleColor)
                        .blur(radius: 10)
                        .opacity(isAnimating ? 0.4 : 0.2)
                        .scaleEffect(isAnimating ? 1.2 : 1.0)
                )
                .overlay(
                    Circle()
                        .stroke(treasure.rarity.circleColor.opacity(0.5), lineWidth: 1.5)
                        .blur(radius: 1)
                )
                .overlay(
                    Image(treasure.type.imageName)
                        .resizable()
                        .scaledToFit()
                        .padding(6)
                )
                .offset(y: 20)
                .zIndex(1)
                .onAppear {
                    withAnimation(
                        Animation
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true)
                    ) {
                        isAnimating = true
                    }
                }
            
            VStack(spacing: 4) {
                Text(treasure.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.top, 25)
                
                Text(treasure.rarity.display)
                    .font(.system(size: 10))
                    .foregroundColor(treasure.rarity.circleColor)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Color(hex: "1E1E2C"))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(treasure.rarity.circleColor.opacity(0.3), lineWidth: 1)
            )
        }
    }
}
