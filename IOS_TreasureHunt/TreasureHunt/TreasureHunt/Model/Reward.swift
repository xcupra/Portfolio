//
//  Reward.swift
//  TreasureHunt
//
//  Created by Kristián Cupra on 26.01.2025.
//

import Foundation
 
struct Reward: Identifiable, Codable {
    var id: String = UUID().uuidString
    var title: String
    var description: String
    var condition: RewardCondition
}
 
struct RewardCondition: Codable {
    var type: String
    var value: Int
}
