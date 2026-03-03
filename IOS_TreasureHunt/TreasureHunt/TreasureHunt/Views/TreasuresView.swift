//
//  TreasuresView.swift
//  TreasureHunt
//
//  Created by Kristián Cupra on 25.01.2025.
//

import SwiftUI

struct TreasuresView: View {
    @StateObject var viewModel = TreasuresViewModel()
    var user: User?
    
    var body: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()
            
            ScrollView {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 2),
                    spacing: 0
                ) {
                    ForEach(Array(viewModel.treasureDetails.enumerated()), id: \.offset) { index, treasure in
                        NavigationLink(destination: TreasureDetailView(treasure: treasure, user: user)) {
                            TreasureItemView(treasure: treasure)
                                .frame(width: 150, height: 150)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Treasures")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
        .onAppear {
            viewModel.fetchUserTreasures { result in
                switch result {
                case .success:
                    print("Poklady úspešne načítané.")
                case .failure(let error):
                    print("Chyba pri načítaní pokladov: \(error.localizedDescription)")
                }
            }
        }
    }
}


struct TreasureItemView: View {
    let treasure: Treasure
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 0) {
            Circle()
                .fill(treasure.rarity.circleColor.opacity(0.2))
                .frame(width: 50, height: 50)
                .background(
                    Circle()
                        .fill(treasure.rarity.circleColor)
                        .blur(radius: 15)
                        .opacity(isAnimating ? 0.4 : 0.2)
                        .scaleEffect(isAnimating ? 1.2 : 1.0)
                )
                .overlay(
                    Circle()
                        .stroke(treasure.rarity.circleColor.opacity(0.5), lineWidth: 2)
                        .blur(radius: 2)
                )
                .overlay(
                    Image(treasure.type.imageName)
                        .resizable()
                        .scaledToFit()
                        .padding(8)
                )
                .offset(y: 25)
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
            
            VStack(spacing: 6) {
                Text(treasure.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding(.top, 35)
                
                Text(treasure.locationName)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(hex: "1E1E2C"))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(treasure.rarity.circleColor.opacity(0.3), lineWidth: 1.5)
            )
        }
    }
}
