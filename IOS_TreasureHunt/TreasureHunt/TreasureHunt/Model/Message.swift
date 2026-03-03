//
//  Message.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 23.01.2025.
//
import SwiftUI

struct Message: Identifiable {
    var id: String = UUID().uuidString
    var text: String
    var imageUrl: String
    var username: String
    var date: Date
    var likes: Int = 0
    var comments: [String] = []
}
