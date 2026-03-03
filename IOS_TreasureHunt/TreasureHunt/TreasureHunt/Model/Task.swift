//
//  Task.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 25.01.2025.
//

import Foundation
 
struct Tasks: Identifiable, Codable {
    var id: String
    var title: String
    var description: String
    var xp: Int
    var conditionValue: Int
}
