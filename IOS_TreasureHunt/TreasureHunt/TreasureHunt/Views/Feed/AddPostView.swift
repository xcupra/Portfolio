//
//  AddPostView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 23.01.2025.
//

import SwiftUI
import PhotosUI

struct AddPostView: View {
    @ObservedObject var feedViewModel: FeedViewModel
    @ObservedObject var authViewModel: AuthViewModel

    @Environment(\.dismiss) private var dismiss

    @State private var text = ""
    @State private var selectedImage: UIImage? = nil
    @State private var selectedPhotoPickerItem: PhotosPickerItem? = nil

    var body: some View {
        NavigationView {
            VStack {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Photo")
                            .font(.headline)
                            .foregroundStyle(.white)

                        if let selectedImage = selectedImage {
                            Image(uiImage: selectedImage)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .shadow(radius: 5)
                        } else {
                            PhotosPicker(selection: $selectedPhotoPickerItem, matching: .images) {
                                HStack {
                                    Image(systemName: "photo")
                                        .font(.headline)
                                        .foregroundStyle(Color(hex: "1DFAE2"))
                                    Text("Select a Photo")
                                        .font(.headline)
                                        .foregroundStyle(Color.white)
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: "1DFAE2"), lineWidth: 2))
                            }
                            .onChange(of: selectedPhotoPickerItem) { newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                                       let uiImage = UIImage(data: data) {
                                        selectedImage = uiImage
                                    }
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading) {
                        Text("Message")
                            .font(.headline)
                            .foregroundStyle(.white)

                        TextField(
                            "",
                            text: $text,
                            prompt: Text("Enter your message...")
                                .foregroundColor(.white)
                        )
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: "38304B")))
                        .foregroundColor(.white)
                    }

                    

                }
                .padding()

                Spacer()

                Button(action: {
                    feedViewModel.addPost(text: text, image: selectedImage, username: authViewModel.activeUserNickname ?? "TestUser")
                    dismiss()
                }) {
                    Text("Post")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 12).fill(text.isEmpty ? Color.gray : Color(hex: "1DFAE2")))
                        .foregroundStyle(.white)
                }
                .disabled(text.isEmpty)
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Add Post")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                ToolbarItem(placement: .navigationBarLeading
                ) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(.red)
                }
            }
        }
    }
}
