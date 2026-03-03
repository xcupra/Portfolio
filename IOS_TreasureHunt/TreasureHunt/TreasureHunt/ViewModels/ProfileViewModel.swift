//
//  ProfileViewModel.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 28.01.2025.
//

import SwiftUI
import Firebase
import FirebaseFirestore

@MainActor
class ProfileViewModel: ObservableObject {
    private let db = Firestore.firestore()
    
    @Published var userProfileImage: UIImage?

    func loadUserProfile(user: User) {
        if let base64String = user.profileImageBase64,
           let data = Data(base64Encoded: base64String),
           let uiImage = UIImage(data: data) {
            self.userProfileImage = uiImage
        } else {
            self.userProfileImage = nil
        }
    }
    
    /// Uloží novou fotku (base64) do Firestore a zároveň upraví local `user` objekt
    func updateProfileImage(for user: User, newImage: UIImage, completion: @escaping (Error?) -> Void) {
        guard let userId = user.id else {
            let error = NSError(domain: "ProfileViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "User has no ID"])
            completion(error)
            return
        }
        
        if let resizedImage = newImage.resized(toWidth: 300),
           let imageData = resizedImage.jpegData(compressionQuality: 0.75) {
            
            let base64String = imageData.base64EncodedString()
            
            db.collection("users").document(userId).updateData([
                "profileImageBase64": base64String
            ]) { error in
                if let error = error {
                    completion(error)
                } else {
                    var updatedUser = user
                    updatedUser.profileImageBase64 = base64String
                    
                    self.loadUserProfile(user: updatedUser)

                    completion(nil)
                }
            }
        } else {
            let error = NSError(domain: "ProfileViewModel", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to resize or encode image"])
            completion(error)
        }
    }
}

