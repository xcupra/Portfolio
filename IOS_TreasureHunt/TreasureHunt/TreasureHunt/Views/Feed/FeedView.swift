//
//  FeedView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 23.01.2025.
//

import SwiftUI

struct FeedView: View {
    @StateObject var authViewModel: AuthViewModel
    @StateObject var feedViewModel: FeedViewModel
    @State private var showAddSheet = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(feedViewModel.posts) { post in
                            NavigationLink(destination:PostDetailView(post: post, feedViewModel: feedViewModel, authViewModel: authViewModel)){
                                    PostCardView(post: post)
                            }
                        }
                    }
                    .padding()
                }
            }
            .foregroundColor(.white)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showAddSheet = true
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(.primary)
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text("Feed")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddPostView(feedViewModel: feedViewModel, authViewModel: authViewModel)
            }
            .onAppear {
                feedViewModel.fetchPosts()
            }
        }
    }
}

struct PostCardView: View {
    let post: Post

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(post.username)
                    .font(.headline.weight(.bold))
                    .foregroundColor(.white)
                Spacer()
                Text(post.createdAt, style: .date)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }

            Text(post.text)
                .foregroundColor(.white)
                .font(.body)

            if !post.imageUrl.isEmpty, let imageData = Data(base64Encoded: post.imageUrl), let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 200)
                    .aspectRatio(16/9, contentMode: .fill)
                    .clipped()
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.primary, lineWidth: 2)
                    )
                    .cornerRadius(10)
            }

            HStack {
                HStack(spacing: 4) {
                    Text("\(post.likes.count)")
                    Image(systemName: "heart.fill")
                        .foregroundColor(.primary)
                }
                HStack(spacing: 4) {
                    Text("\(post.comments.count)")
                    Image(systemName: "message.fill")
                        .foregroundColor(.primary)
                }
                Spacer()
            }
            .padding(.top, 8)
        }
        .padding()
        .background(Color.secondary)
        .cornerRadius(12)
    }
}
