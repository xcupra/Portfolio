//
//  HomeViewModel.swift
//  TreasureHunt
//
//  Created by Kristián Cupra on 24.01.2025.
//


import Foundation
import SwiftUI
import HealthKit
import Firebase
import FirebaseAuth

@MainActor
class HomeViewModel: ObservableObject {
    
    @Published var steps: Int = 0
    @Published var lastSavedStepsTaken: Int = 0
    private let db = Firestore.firestore()
    @Published var users: [User] = []
    @Published var connector: WatchConnector = WatchConnector()
    
    func requestHealthAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        try? await HKHealthStore().requestAuthorization(toShare: [], read: [HKQuantityType(.stepCount)])
    }
    
    init() {
        
    }
    
    
    func fetchLastSavedStepsTaken() async {
        guard let currentUser = Auth.auth().currentUser else {
            return
        }
        
        let userId = currentUser.uid
        let userRef = db.collection("users").document(userId)
        
        do {
            let document = try await userRef.getDocument()
            if let data = document.data() {
                self.lastSavedStepsTaken = data["stepsTaken"] as? Int ?? 0
                print("Načítané posledné kroky z databázy (stepsTaken): \(self.lastSavedStepsTaken)")
            } else {
                print("Dokument používateľa neexistuje.")
                self.lastSavedStepsTaken = 0
            }
        } catch {
            print("Chyba pri načítaní údajov: \(error.localizedDescription)")
            self.lastSavedStepsTaken = 0
        }
    }
    
    
    func updateUserSteps() async {
        await calculateSteps()
        await fetchLastSavedStepsTaken()
        guard let currentUser = Auth.auth().currentUser else {
            return
        }
        
        let userId = currentUser.uid
        let userRef = db.collection("users").document(userId)
        
        
        do {
            if let user = try await fetchUserById(userId: userId) {
                connector.sendUser(user, steps: steps)
                
            } else {
                print("User not found")
            }
        } catch {
            print("Error fetching user: \(error)")
        }
        
        if steps != 0 {
            if steps > lastSavedStepsTaken {
                let newStepsToAdd = steps - lastSavedStepsTaken
                
                userRef.updateData([
                    "steps": FieldValue.increment(Int64(newStepsToAdd)),
                    "stepsTaken": steps
                ]) { error in
                    if let error = error {
                    } else {
                        self.lastSavedStepsTaken = self.steps
                    }
                }
            }
        }else {
            userRef.updateData([
                "stepsTaken": 0
            ]) { error in
                if let error = error {
                } else {
                    self.lastSavedStepsTaken = self.steps
                }
            }
        }
        
    }
    
    
    func calculateSteps() async {
        let dateEnd = Date.now
        let dateStart = Calendar.current.startOfDay(for: .now)
        
        let dayComponent = DateComponents(day: 1)
        
        let predicate = HKQuery.predicateForSamples(withStart: dateStart, end: dateEnd, options: .strictStartDate)
        let samplePredicate = HKSamplePredicate.quantitySample(type: HKQuantityType(.stepCount), predicate: predicate)
        
        let descriptor = HKStatisticsCollectionQueryDescriptor(
            predicate: samplePredicate, options: .cumulativeSum, anchorDate: dateStart, intervalComponents: dayComponent
        )
        
        let result = try? await descriptor.result(for: HKHealthStore())
        
        result?.enumerateStatistics(from: dateStart, to: dateEnd) { statistics, stop in
            let steps = Int(statistics.sumQuantity()?.doubleValue(for: .count()) ?? 0)
            DispatchQueue.main.async {
                self.steps = steps
            }
        }
    }
    
    func fetchUsers() {
            db.collection("users").addSnapshotListener { [weak self] snapshot, error in
                guard let documents = snapshot?.documents else {
                    return
                }

                self?.users = documents.compactMap { document -> User? in
                    let data = document.data()

                    // Extrahovanie a mapovanie údajov z dokumentu
                    guard
                        let nickname = data["nickname"] as? String,
                        let role = data["role"] as? String,
                        let steps = data["steps"] as? Int,
                        let stepsTaken = data["stepsTaken"] as? Int,
                        let currentXp = data["currentXp"] as? Int
                    else {
                        return nil
                    }

                    let email = data["email"] as? String
                    
                    let profileImageBase64 = data["profileImageBase64"] as? String

                    // Mapovanie položiek (`items`) na model `Treasure`
                    let itemsData = data["items"] as? [[String: Any]]
                    let items: [Treasure]? = itemsData?.compactMap { itemData in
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
                    }

                    // Mapovanie odmien (`rewards`) na model `Reward`
                    let rewardsData = data["rewards"] as? [[String: Any]]
                    let rewards: [Reward]? = rewardsData?.compactMap { rewardData in
                        guard
                            let id = rewardData["id"] as? String,
                            let title = rewardData["title"] as? String,
                            let description = rewardData["description"] as? String,
                            let conditionData = rewardData["condition"] as? [String: Any],
                            let conditionType = conditionData["type"] as? String,
                            let conditionValue = conditionData["value"] as? Int
                        else {
                            return nil
                        }

                        return Reward(
                            id: id,
                            title: title,
                            description: description,
                            condition: RewardCondition(type: conditionType, value: conditionValue)
                        )
                    }

                    // Vytvorenie a vrátenie objektu `User`
                    return User(
                        id: document.documentID,
                        nickname: nickname,
                        role: role,
                        steps: steps,
                        stepsTaken: stepsTaken,
                        currentXp: currentXp,
                        email: email,
                        items: items ?? [],
                        rewards: rewards ?? [],
                        profileImageBase64: profileImageBase64
                    )
                }
                .sorted(by: { $0.steps > $1.steps })
            }
        }
    
    func fetchUserById(userId: String) async throws -> User? {
        do {
            let document = try await Firestore.firestore()
                .collection("users")
                .document(userId)
                .getDocument()
            
            guard let data = document.data() else {
                print("⚠️ Document for user \(userId) does not exist.")
                return nil
            }
            
            // Extract required fields
            guard
                let nickname = data["nickname"] as? String,
                let role = data["role"] as? String,
                let steps = data["steps"] as? Int,
                let stepsTaken = data["stepsTaken"] as? Int,
                let currentXp = data["currentXp"] as? Int
            else {
                print("⚠️ Document with ID \(document.documentID) has incorrect structure.")
                return nil
            }
            
            let email = data["email"] as? String
            
            // Parse treasures
            let itemsData = data["items"] as? [[String: Any]] ?? []
            let items = itemsData.compactMap { itemData -> Treasure? in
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
            }
            
            // Parse rewards
            let rewardsData = data["rewards"] as? [[String: Any]] ?? []
            let rewards = rewardsData.compactMap { rewardData -> Reward? in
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
            }
            
            let user = User(
                id: document.documentID,
                nickname: nickname,
                role: role,
                steps: steps,
                stepsTaken: stepsTaken,
                currentXp: currentXp,
                email: email ?? "",
                items: items,
                rewards: rewards
            )
            
            print("✅ User successfully loaded: \(user.nickname)")
            return user
            
        } catch {
            print("❌ Error loading user from Firestore: \(error.localizedDescription)")
            throw error
        }
    }
    
    func fetchUserTreasures(userId: String) async throws -> [Treasure] {
        do {
            let document = try await Firestore.firestore()
                .collection("users")
                .document(userId)
                .getDocument()
            
            guard let data = document.data() else {
                print("⚠️ Document for user \(userId) does not exist.")
                return []
            }
            
            // Parse only treasures
            let itemsData = data["items"] as? [[String: Any]] ?? []
            let items = itemsData.compactMap { itemData -> Treasure? in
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
            }
            
            print("✅ Successfully loaded \(items.count) treasures for user \(userId)")
            return items
            
        } catch {
            print("❌ Error loading treasures from Firestore: \(error.localizedDescription)")
            throw error
        }
    }

}
