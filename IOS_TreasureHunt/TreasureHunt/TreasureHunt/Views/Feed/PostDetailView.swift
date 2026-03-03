//
//  PostDetailView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 23.01.2025.
//

import SwiftUI

struct PostDetailView: View {
    let post: Post
    @ObservedObject var feedViewModel: FeedViewModel
    @ObservedObject var authViewModel: AuthViewModel
    @State private var newComment = ""

    var body: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                // main card
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(post.username)
                            .font(.headline)
                            .foregroundColor(.white)
                        Spacer()
                        Text(post.createdAt, style: .date)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    Text(post.text)
                        .font(.body)
                        .foregroundColor(.white)

                    // img
                    if !post.imageUrl.isEmpty,
                       let imageData = Data(base64Encoded: post.imageUrl),
                       let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.primary, lineWidth: 2)
                            )
                            .cornerRadius(10)
                    }

                    // Like&Comments
                    HStack {
                        Button(action: {
                            feedViewModel.toggleLike(postId: post.id, username: authViewModel.activeUserNickname ?? "Anonymous")
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: post.likes.contains(authViewModel.activeUserNickname ?? "")
                                      ? "heart.fill"
                                      : "heart")
                                    .foregroundColor(post.likes.contains(authViewModel.activeUserNickname ?? "")
                                                     ? Color.primary
                                                     : .gray)
                                Text("\(post.likes.count)")
                                    .foregroundColor(.white)
                                    .font(.subheadline)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())

                        HStack(spacing: 4) {
                            Image(systemName: "message.fill")
                                .foregroundColor(.primary)
                            Text("\(post.comments.count)")
                                .foregroundColor(.white)
                                .font(.subheadline)
                        }

                        Spacer()
                    }
                }
                .padding()
                .background(Color.secondary)
                .cornerRadius(12)

                // headline comments
                Text("Comments")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top)

                // comments
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(post.comments) { comment in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(comment.username)
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                Text(comment.text)
                                    .foregroundColor(.gray)
                                    .font(.body)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color.secondary)
                            .cornerRadius(12)
                        }
                    }
                }

                // Add comment button
                VStack {
                    TextField(
                            "",
                            text: $newComment,
                            prompt: Text("Add a comment...")
                                .foregroundColor(.white)
                        )
                        .padding()
                        .background(Color.secondary)
                        .cornerRadius(8)
                        .foregroundColor(.white)

                    Button(action: {
                        let comment = Comment(
                            id: UUID().uuidString,
                            username: authViewModel.activeUserNickname ?? "testUser",
                            text: newComment,
                            createdAt: Date()
                        )
                        feedViewModel.addComment(to: post.id, comment: comment)
                        newComment = ""
                    }) {
                        Text("Post Comment")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.primary)
                            .foregroundColor(.black)
                            .cornerRadius(8)
                    }
                    .disabled(newComment.isEmpty)
                }
                .padding([.leading, .trailing, .bottom])
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("\(post.username)'s post")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
    }
}
