//
//  MessageView.swift
//  TreasureHunt
//
//  Created by Kristián Cupra on 26.01.2025.
//

import Foundation
import SwiftUI
struct MessageModalView: View {
    var treasure: Treasure
    @State private var message = ""
    @Environment(\.presentationMode) var presentationMode
    @StateObject var feedViewModel = FeedViewModel()
    var user: User?
    var body: some View {
        NavigationView {
            ZStack {
                Color.background
                    .ignoresSafeArea()
                VStack(spacing: 20) {
                    
                    Image(treasure.type.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(12)
                    
                    VStack(alignment: .leading) {
                        Text("Message")
                            .font(.headline)
                            .foregroundStyle(.white)

                        TextField(
                            "",
                            text: $message,
                            prompt: Text("Enter your message...")
                                .foregroundColor(.white)
                        )
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: "38304B")))
                        .foregroundColor(.white)
                    }
                    Spacer()
                    
                    Button(action: {
                        feedViewModel.addPost(text: message, image: UIImage(named: treasure.type.imageName),username: user?.nickname ?? "no name")
                            presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Send")
                            .font(.headline)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background (
                            RoundedRectangle(cornerRadius: 12)
                                .fill(message.isEmpty ? Color.gray : Color(hex: "1DFAE2"))
                            )
                            .foregroundStyle(.white)
                    }
                    .disabled(message.isEmpty)
                    .padding()
                    
                }
                .padding()
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") {
                            presentationMode.wrappedValue.dismiss()
                        }
                        .foregroundColor(.red)
                    }
                    
                    ToolbarItem(placement: .principal) {
                        Text("Add Post")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }
}
