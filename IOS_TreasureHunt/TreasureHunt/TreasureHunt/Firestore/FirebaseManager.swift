//
//  FirebaseManager.swift
//  TreasureHunt
//
//  Created by Adam Michenka on 24.01.2025.
//


import FirebaseFirestore
import FirebaseStorage

class FirebaseManager {
    static let shared = FirebaseManager() 
    
    let db: Firestore
    let storage: Storage
    
    private init() {
        db = Firestore.firestore()
        storage = Storage.storage()
    }
}
