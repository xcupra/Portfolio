//
//  ButtonStyles.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 23.01.2025.
//

import Foundation
import SwiftUI
 
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
 
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .bold))
            .frame(width: 100)
            .foregroundStyle(Color.white)
            .padding()
            .background(Color.primary)
            .cornerRadius(15)
            .shadow(color: .black.opacity(0.4), radius: 2)
            .opacity(configuration.isPressed ? 0.5 : 1)
            .opacity(isEnabled ? 1 : 0.3)
    }
}
 
extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primaryButtonStyle: PrimaryButtonStyle {
        PrimaryButtonStyle()
    }
}
 
#Preview {
    VStack {
 
        Button("primary button style") {
 
        }
        .buttonStyle(PrimaryButtonStyle())
        
 
        Button("primary button style") {
 
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(true)
    }
    .padding()
 
}


struct MetallicButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 25)
                .fill(
                    LinearGradient(
                        colors: [Color.primary.opacity(0.8), Color.primary],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(maxWidth: .infinity)
                .frame(height: 55)
                .overlay(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.5),
                                    Color.white.opacity(0.2),
                                    Color.white.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
                .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
            
            configuration.label
                .font(.headline)
                .foregroundColor(.white)
                .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
        }
    }
}

struct LocationButton: View {
    let title: String
    let action: () -> Void
    let isPrimary: Bool
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isPrimary ? Color.primary : Color.secondary)
                .foregroundColor(.white)
                .cornerRadius(10)
        }
        .padding(.horizontal)
    }
}
