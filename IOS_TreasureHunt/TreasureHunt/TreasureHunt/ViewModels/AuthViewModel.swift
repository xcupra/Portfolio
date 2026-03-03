//
//  AuthViewModel.swift
//  TreasureHunt
//
//  Created by Adam Michenka on 24.01.2025.
//
import Foundation
import SwiftUI
import FirebaseAuth
import FirebaseFirestore

@MainActor
class AuthViewModel: ObservableObject {
    @Published var nickname = ""
    @Published var email = ""
    @Published var password = ""
    @Published var isLoggedIn = false
    @Published var errorMessage: String?
    @Published var activeUserNickname: String?
    @Published var activeUser: User?  // Přihlášený uživatel s kompletními daty

    private let db = FirebaseManager.shared.db

    init() {
        checkIfUserIsLoggedIn()
    }

    func checkIfUserIsLoggedIn() {
        if let _ = Auth.auth().currentUser {
            self.isLoggedIn = true
            fetchActiveUserNickname()
        }
    }

    func register(confirmPassword: String) {
        guard !nickname.isEmpty else {
            errorMessage = "Nickname cannot be empty."
            return
        }
        guard isValidEmail(email) else {
            errorMessage = "Invalid email address."
            return
        }
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            return
        }

        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            if let error = error {
                DispatchQueue.main.async {
                    self?.errorMessage = "Registration failed: \(error.localizedDescription)"
                }
                return
            }

            guard let userID = result?.user.uid else { return }
            self?.db.collection("users").document(userID).setData([
                "nickname": self?.nickname ?? "",
                "email": self?.email ?? "",
                "stepsTaken": 0,
                "steps": 0,
                "currentXp": 0,
                "items": [],
                "role": "beginner",
                "admin": false,
                "rewards": [],
                // Nově přidané – pokud chceme výchozí (prázdný) profilImageBase64:
                "profileImageBase64": ""
            ]) { error in
                if let error = error {
                    DispatchQueue.main.async {
                        self?.errorMessage = "Failed to save user data: \(error.localizedDescription)"
                    }
                } else {
                    DispatchQueue.main.async {
                        self?.isLoggedIn = true
                        self?.activeUserNickname = self?.nickname
                        self?.errorMessage = nil
                    }
                }
            }
        }
    }

    func login() {
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            if let error = error {
                DispatchQueue.main.async {
                    self?.errorMessage = "Login failed: \(error.localizedDescription)"
                }
                return
            }
            
            DispatchQueue.main.async {
                self?.isLoggedIn = true
                self?.fetchActiveUserNickname()
                self?.errorMessage = nil
            }
        }
    }

    func logout() {
        do {
            try Auth.auth().signOut()
            DispatchQueue.main.async {
                self.isLoggedIn = false
                self.activeUserNickname = nil
                self.activeUser = nil
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Logout failed: \(error.localizedDescription)"
            }
        }
    }

    /// Metoda, která načte kompletní data aktuálního uživatele z Firestore, včetně profilImageBase64
    func fetchCurrentUser() async {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ Error: User is not logged in.")
            return
        }

        do {
            let document = try await db.collection("users").document(userId).getDocument()

            if let data = document.data() {
                guard
                    let nickname = data["nickname"] as? String,
                    let role = data["role"] as? String,
                    let steps = data["steps"] as? Int,
                    let stepsTaken = data["stepsTaken"] as? Int,
                    let currentXp = data["currentXp"] as? Int
                else {
                    print("⚠️ Document with ID \(document.documentID) has incorrect structure.")
                    return
                }

                let email = data["email"] as? String

                // Profilová fotka v base64
                let profileImageBase64 = data["profileImageBase64"] as? String

                // Dekódování items (pokud se používá)
                let itemsData = data["items"] as? [[String: Any]]
                let items: [Treasure] = itemsData?.compactMap { itemData in
                    guard
                        let id = itemData["id"] as? String,
                        let name = itemData["name"] as? String,
                        let latitude = itemData["latitude"] as? Double,
                        let longitude = itemData["longitude"] as? Double,
                        let rarityString = itemData["rarity"] as? String,
                        let typeString = itemData["type"] as? String,
                        let rarity = TreasureRarity(rawValue: rarityString),
                        let type = TreasureType(rawValue: typeString)
                    else {
                        print("⚠️ Item in document \(document.documentID) has incorrect structure.")
                        return nil
                    }

                    return Treasure(
                        id: id,
                        name: name,
                        latitude: latitude,
                        longitude: longitude,
                        locationName: itemData["locationName"] as? String ?? "",
                        rarity: rarity,
                        type: type
                    )
                } ?? []

                // Dekódování rewards (pokud se používá)
                let rewardsData = data["rewards"] as? [[String: Any]]
                let rewards: [Reward] = rewardsData?.compactMap { rewardData in
                    guard
                        let id = rewardData["id"] as? String,
                        let title = rewardData["title"] as? String,
                        let description = rewardData["description"] as? String,
                        let conditionData = rewardData["condition"] as? [String: Any],
                        let conditionType = conditionData["type"] as? String,
                        let conditionValue = conditionData["value"] as? Int
                    else {
                        print("⚠️ Reward in document \(document.documentID) has incorrect structure.")
                        return nil
                    }

                    return Reward(
                        id: id,
                        title: title,
                        description: description,
                        condition: RewardCondition(type: conditionType, value: conditionValue)
                    )
                } ?? []

                // Sestavení objektu User
                let user = User(
                    id: document.documentID,
                    nickname: nickname,
                    role: role,
                    steps: steps,
                    stepsTaken: stepsTaken,
                    currentXp: currentXp,
                    email: email ?? "",
                    items: items,
                    rewards: rewards,
                    profileImageBase64: profileImageBase64 // <--- Důležité
                )

                self.activeUser = user
                self.activeUserNickname = nickname

                print("✅ Current user successfully loaded: \(user.nickname)")
            } else {
                print("⚠️ Document for the current user does not exist.")
            }
        } catch {
            print("❌ Error loading user from Firestore: \(error.localizedDescription)")
        }
    }

    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }

    /// Rychlá metoda, která jen načte přezdívku (pro zobrazení) – ne kompletního uživatele.
    private func fetchActiveUserNickname() {
        guard let userID = Auth.auth().currentUser?.uid else { return }
        db.collection("users").document(userID).getDocument { [weak self] document, _ in
            if let document = document, document.exists, let data = document.data() {
                self?.activeUserNickname = data["nickname"] as? String
            }
        }
    }
}

