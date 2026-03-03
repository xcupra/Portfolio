//
//  Post.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 23.01.2025.
//

import Foundation

struct Post: Identifiable, Codable {
    var id: String
    var text: String
    var imageUrl: String
    var username: String
    var createdAt: Date
    var likes: [String]
    var comments: [Comment]
}

struct Comment: Identifiable, Codable {
    var id: String
    var username: String
    var text: String
    var createdAt: Date
}
