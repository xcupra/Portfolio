//
//  WatchConnector.swift
//  TreasureHunt
//
//  Created by Kristián Cupra on 29.01.2025.
//

import Foundation
import WatchConnectivity

class WatchConnector: NSObject, WCSessionDelegate, ObservableObject {
    private var session: WCSession
    
    init(session: WCSession = .default) {
        self.session = session
        super.init()
        session.delegate = self
        session.activate()
    }
    
    
    func sendUser(_ user: User, steps: Int) {
            if session.isReachable {
                do {
                    
                    print("krokov v sendUser" + "\(user.steps)")
                    print("pocet Treasures" + "\(user.items.count)")
                    print("pocet Treasures" + "\(user.rewards.count)")
                    let userData = try JSONEncoder().encode(user)
                    if var userDictionary = try JSONSerialization.jsonObject(with: userData) as? [String: Any] {
                        
                        userDictionary["stepsPerDay"] = steps
                        print("name \(user.nickname)")
                        print("steps user \(user.steps)")
                        
                        userDictionary["stepsUser"] = user.steps
                        
                        session.sendMessage(userDictionary, replyHandler: nil) { error in
                            print("Error sending user data to watch: \(error.localizedDescription)")
                        }
                    }
                    let decodedUser = try JSONDecoder().decode(User.self, from: userData)
                    
                    // Aktualizácia používateľa
                    print("decoded user \(decodedUser.steps)")
                } catch {
                    print("Failed to encode user data: \(error.localizedDescription)")
                }
            } else {
                print("Watch is not reachable")
            }
        }
    
    // Aktivácia WCSession
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        print("Phone session activated with state: \(activationState)")
    }
    
    func sessionDidBecomeInactive(_ session: WCSession) {
        print("Phone session became inactive")
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        print("Phone session deactivated")
        session.activate()
    }
    
    // Prijatie správy z hodiniek (ak je potrebné)
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        print("Received message from watch:", message)
    }
}

