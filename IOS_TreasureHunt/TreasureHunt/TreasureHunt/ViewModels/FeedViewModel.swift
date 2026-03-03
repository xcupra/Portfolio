//
//  FeedViewModel.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 23.01.2025.
//


import Foundation
import Firebase
import FirebaseFirestore
import FirebaseStorage

class FeedViewModel: ObservableObject {
    @Published var posts: [Post] = []

    private let db = FirebaseManager.shared.db
    private let storage = FirebaseManager.shared.storage

    func fetchPosts() {
        db.collection("messages")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    return
                }
                guard let documents = snapshot?.documents else { return }
                self.posts = documents.compactMap { doc in
                    try? doc.data(as: Post.self)
                }
            }
    }
    
    func toggleLike(postId: String, username: String) {
        guard let index = posts.firstIndex(where: { $0.id == postId }) else { return }

        var updatedLikes = posts[index].likes

        if updatedLikes.contains(username) {
            updatedLikes.removeAll { $0 == username }
        } else {
            updatedLikes.append(username)
        }

        posts[index].likes = updatedLikes

        db.collection("messages").document(postId).updateData([
            "likes": updatedLikes
        ]) { error in
            if let error = error {
                print("Failed to update likes: \(error)")
            }
        }
    }

    func addPost(text: String, image: UIImage?, username: String) {
        guard !text.isEmpty else { return }

        let postId = UUID().uuidString
        var imageBase64 = ""

        if let resizedImage = image?.resized(toWidth: 500),
           let imageData = resizedImage.jpegData(compressionQuality: 0.5) {
            imageBase64 = imageData.base64EncodedString()
        }

        let newPost = Post(
            id: postId,
            text: text,
            imageUrl: imageBase64,
            username: username,
            createdAt: Date(),
            likes: [],
            comments: []
        )

        do {
            try db.collection("messages").document(postId).setData(from: newPost)
        } catch {
            print("Error adding post: \(error)")
        }
    }

    private func uploadImage(_ image: UIImage, postId: String, completion: @escaping (Result<String, Error>) -> Void) {
        let storageRef = storage.reference().child("images/\(postId).jpg")
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            completion(.failure(NSError(domain: "ImageConversion", code: -1, userInfo: nil)))
            return
        }

        storageRef.putData(imageData, metadata: nil) { _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            storageRef.downloadURL { url, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                if let url = url {
                    completion(.success(url.absoluteString))
                }
            }
        }
    }

    private func savePostToFirestore(postId: String, text: String, imageUrl: String, username: String) {
        let newPost = Post(
            id: postId,
            text: text,
            imageUrl: imageUrl,
            username: username,
            createdAt: Date(),
            likes: [],
            comments: []
        )

        do {
            try db.collection("messages").document(postId).setData(from: newPost)
        } catch {
            print("Error adding post: \(error)")
        }
    }

    func addComment(to postId: String, comment: Comment) {
        db.collection("messages").document(postId).updateData([
            "comments": FieldValue.arrayUnion([try? Firestore.Encoder().encode(comment)])
        ])
    }
}

extension UIImage {
    func resized(toWidth width: CGFloat) -> UIImage? {
        let canvasSize = CGSize(width: width, height: CGFloat(ceil(width / size.width * size.height)))
        UIGraphicsBeginImageContextWithOptions(canvasSize, false, 0.8)
        defer { UIGraphicsEndImageContext() }
        draw(in: CGRect(origin: .zero, size: canvasSize))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
}
