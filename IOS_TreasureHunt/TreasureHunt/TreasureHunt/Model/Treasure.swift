//
//  Treasure.swift
//  TreasureHunt
//
//  Created by Adam Michenka on 25.01.2025.
//

import Foundation
import SwiftUI

struct CollectedTreasureInfo: Identifiable, Equatable {
    let treasure: Treasure
    let collectedAt: Date
    var id: String { treasure.id }
}


struct Treasure: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
    let locationName: String
    let rarity: TreasureRarity
    let type: TreasureType
    
    init(id: String = UUID().uuidString,
         name: String,
         latitude: Double,
         longitude: Double,
         locationName: String = "",
         rarity: TreasureRarity = .common,
         type: TreasureType = .chest) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.locationName = locationName
        self.rarity = rarity
        self.type = type
    }
    
    var modelName: String {
            if rarity == .legendary {
                return "shiny_\(type.modelName)"
            } else {
                return type.modelName
            }
        }
}


enum TreasureRarity: String, Codable, CaseIterable {
    case common = "common"
    case rare = "rare"
    case epic = "epic"
    case legendary = "legendary"
    
    var emoji: String {
        switch self {
        case .common: return "🥉"
        case .rare: return "🥈"
        case .epic: return "🥇"
        case .legendary: return "🏆"
        }
    }
    
    var display: String {
        "\(emoji) \(rawValue.capitalized)"
    }
    
}

enum TreasureType: String, Codable, CaseIterable {
    case chest = "chest"
    case coin = "coin"
    case diamond = "diamond"
    
    var emoji: String {
        switch self {
        case .chest: return "🗝️"
        case .coin: return "🪙"
        case .diamond: return "💍"
        }
    }
    
    var display: String {
        "\(emoji) \(rawValue.capitalized)"
    }
    
    
    var imageName: String {
        switch self {
        case .chest: return "golden_set"
        case .coin: return "coin"
        case .diamond: return "diamond"
        }
    }
    
    var modelName: String {
        switch self {
        case .chest: return "chest.usdz"
        case .coin: return "coin.usdz"
        case .diamond: return "diamond.usdz"
        }
    }
}



extension TreasureRarity {
    var circleColor: Color {
        switch self {
        case .common: return .gray
        case .rare: return .blue
        case .epic: return .purple
        case .legendary: return .yellow
        }
    }
}
