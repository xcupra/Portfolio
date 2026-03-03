//
//  CoreDataController.swift
//  TreasureHunt Watch App
//
//  Created by Kristián Cupra on 29.01.2025.
//

import Foundation
import CoreData

class CoreDataController: ObservableObject {
    let container = NSPersistentContainer(name: "UserDatabase")
    
    init() {
        container.loadPersistentStores{ description, error in
            if let error = error {
                print("Core Data Failed")
            }
        }
    }
}

