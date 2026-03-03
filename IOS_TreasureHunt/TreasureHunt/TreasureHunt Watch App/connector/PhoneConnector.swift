//
//  PhoneConnector.swift
//  TreasureHunt Watch App
//
//  Created by Kristián Cupra on 29.01.2025.
//

import Foundation
import WatchConnectivity
import CoreData

class PhoneConnector: NSObject, WCSessionDelegate, ObservableObject {
    private var session: WCSession
    private var userViewModel: UserViewModel // ViewModel pre Core Data
    
    @Published var user: User? // Publikovaná premenná na uloženie prijatého používateľa
    @Published var steps: Int = 0
    @Published var userSteps: Int = 0
    
    init(session: WCSession = .default, userViewModel: UserViewModel) {
        self.session = session
        self.userViewModel = userViewModel
        super.init()
        session.delegate = self
        session.activate()
    }
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        print("Watch session activated with state: \(activationState)")
    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        DispatchQueue.main.async {
            do {
                // Serializácia správy späť na JSON dáta
                let jsonData = try JSONSerialization.data(withJSONObject: message)
                
                // Dekódovanie JSON dát do objektu User
                let decodedUser = try JSONDecoder().decode(User.self, from: jsonData)
                
                // Aktualizácia používateľa
                self.user = decodedUser
                
                // Aktualizácia krokov (ak sú súčasťou správy)
                if let receivedSteps = message["steps"] as? Int {
                    self.steps = receivedSteps
                }
                if let userSteps = message["userSteps"] as? Int {
                    self.userSteps = userSteps
                }
                
                // Uloženie používateľa do Core Data
                self.userViewModel.saveUser(user: decodedUser)
                
                print("Received user on watch:")
                print("Nickname: \(decodedUser.nickname)")
                print("Nickname: \(decodedUser.items.count)")
                print("Nickname: \(decodedUser.rewards.count)")
                print("krokov user: \(decodedUser.steps)")
                print("Steps from message: \(self.steps)")
                print("userSteps from message: \(self.userSteps)")
                
            } catch {
                print("Failed to decode user data or steps: \(error.localizedDescription)")
            }
        }
    }
}
