//
//  User.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 25.01.2025.
//

import Foundation


struct User: Codable, Identifiable {
    var id: String? = UUID().uuidString
    var nickname: String
    var role: String
    var steps: Int
    var stepsTaken: Int
    var currentXp: Int
    var email: String?
    var items: [Treasure]
    var rewards: [Reward]
    
    var profileImageBase64: String?
}
