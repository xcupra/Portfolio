//
//  TreasuresViewModel.swift
//  TreasureHunt
//
//  Created by Kristián Cupra on 25.01.2025.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth


class TreasuresViewModel: ObservableObject {
    let db = Firestore.firestore()
    
    @Published var treasureDetails: [Treasure] = []

    /// Načíta poklady aktuálneho používateľa z poľa `items` a uloží ich do `treasureDetails`
    func fetchUserTreasures(completion: @escaping (Result<Void, Error>) -> Void) {
        guard let currentUser = Auth.auth().currentUser else {
            completion(.failure(NSError(domain: "User not logged in", code: 401, userInfo: nil)))
            return
        }
        
        let userRef = db.collection("users").document(currentUser.uid)
        
        userRef.getDocument { document, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let document = document, document.exists,
                  let items = document.get("items") as? [[String: Any]] else {
                DispatchQueue.main.async {
                    self.treasureDetails = []
                }
                completion(.success(()))
                return
            }
            
            // Mapovanie položiek na model Treasure
            do {
                let treasures = try items.compactMap { itemDict -> Treasure? in
                    guard
                        let id = itemDict["id"] as? String,
                        let name = itemDict["name"] as? String,
                        let locationName = itemDict["locationName"] as? String,
                        let rarityString = itemDict["rarity"] as? String,
                        let typeString = itemDict["type"] as? String,
                        let collectedAtTimestamp = itemDict["collectedAt"] as? Timestamp else {
                            print("⚠️ Skipping invalid item: \(itemDict)")
                            return nil
                        }
                    
                    // Konverzia reťazcov na enum hodnoty (s predvolenými hodnotami)
                    guard
                        let rarity = TreasureRarity(rawValue: rarityString),
                        let type = TreasureType(rawValue: typeString) else {
                            print("⚠️ Invalid rarity or type for item with ID \(id)")
                            return nil
                        }
                    
                    // Ošetrenie chýbajúcich hodnôt pre latitude a longitude (predvolené hodnoty)
                    let latitude = itemDict["latitude"] as? Double ?? 0.0
                    let longitude = itemDict["longitude"] as? Double ?? 0.0
                    
                    return Treasure(
                        id: id,
                        name: name,
                        latitude: latitude,
                        longitude: longitude,
                        locationName: locationName,
                        rarity: rarity,
                        type: type
                        
                    )
                }
                
                DispatchQueue.main.async {
                    self.treasureDetails = treasures
                    completion(.success(()))
                }
            } catch {
                completion(.failure(error))
            }
        }
    }
}
