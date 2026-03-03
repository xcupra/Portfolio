//
//  RewardViewModel.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 25.01.2025.
//
 
import Foundation
import FirebaseFirestore
 
class RewardViewModel: ObservableObject {
    @Published var rewards: [Reward] = []
    private let db = Firestore.firestore()
 
    init() {
        fetchRewards()
    }
 
    /// Načtení globálních odměn z Firestore
    func fetchRewards() {
        db.collection("rewards").getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching rewards: \(error)")
                return
            }
            
            self.rewards = snapshot?.documents.compactMap { try? $0.data(as: Reward.self) } ?? []
        }
    }
 
    /// Zkontroluje, zda uživatel splnil podmínky některých odměn, a odemkne je
    func checkAndUnlockRewards(for user: User) async {
        guard let userId = user.id else { return }
 
        for reward in rewards {
            // Ověř, zda uživatel již tuto odměnu má (porovnáváme podle ID)
            if user.rewards.contains(where: { $0.id == reward.id }) {
                continue // Odměna již byla přidána
            }
 
            // Ověř, zda uživatel splňuje podmínky pro odměnu
            if isConditionMet(for: reward.condition, user: user) {
                await unlockReward(reward: reward, for: userId)
            }
        }
    }
    
    /// Ověří splnění podmínek odměny
    private func isConditionMet(for condition: RewardCondition, user: User) -> Bool {
        switch condition.type {
        case "steps":
            return user.steps >= condition.value
        case "stepsTaken":
            return user.stepsTaken >= condition.value
        default:
            return false
        }
    }
 
 
    /// Odemkne odměnu uživateli
    private func unlockReward(reward: Reward, for userId: String) async {
        do {
            let rewardData = try Firestore.Encoder().encode(reward)
            try await db.collection("users").document(userId).updateData([
                "rewards": FieldValue.arrayUnion([rewardData])
            ])
            print("✅ Odměna \(reward.title) byla přidána uživateli s ID \(userId).")
        } catch {
            print("❌ Chyba při přidávání odměny \(reward.title): \(error.localizedDescription)")
        }
    }
    
    /// Inicializace globálních odměn v databázi (volitelné)
    func initializeRewards() {
        db.collection("rewards").getDocuments { [weak self] snapshot, error in
            if let error = error {
                print("Error checking rewards existence: \(error)")
                return
            }
            
            if let documents = snapshot?.documents, !documents.isEmpty {
                print("Rewards already exist. Initialization skipped.")
                return
            }
 
            let initialRewards = [
                           //CELKOVE KROKY
                           Reward(title: "Wooden Walker", description: "Walk 100,000 Steps", condition: RewardCondition(type: "steps", value: 100000)),
                           Reward(title: "Silver Walker", description: "Walk 100,000 steps to unlock this reward.", condition: RewardCondition(type: "steps", value: 100000)),
                           Reward(title: "Golden Walker", description: "Walk 500,000 steps to unlock this reward.", condition: RewardCondition(type: "steps", value: 500000)),
                           Reward(title: "Diamond Walker", description: "Walk 1,000,000 steps to unlock this reward.", condition: RewardCondition(type: "steps", value: 1000000)),
                           Reward(title: "Master Walker", description: "Walk 2,000,000 steps to unlock this reward.", condition: RewardCondition(type: "steps", value: 2000000)),
                           
                           //DAILY TASKY todo FIX
                           //Reward(title: "Complete 10 Tasks", description: "Complete 10 daily tasks to unlock this reward.", condition: RewardCondition(type: "tasks", value: 10)),
                           
                           // DAILY KROKY
                           Reward(title: "Turtle", description: "Walk 5,000 steps in one day to unlock this reward.", condition: RewardCondition(type: "stepsTaken", value: 5000)),
                           Reward(title: "Elephant", description: "Walk 10,000 steps in one day to unlock this reward.", condition: RewardCondition(type: "stepsTaken", value: 10000)),
                           Reward(title: "Rabbit", description: "Walk 15,000 steps in one day to unlock this reward.", condition: RewardCondition(type: "stepsTaken", value: 15000)),
                           Reward(title: "Deer", description: "Walk 20,000 steps in one day to unlock this reward.", condition: RewardCondition(type: "stepsTaken", value: 20000)),
                           Reward(title: "Cheetah", description: "Walk 25,000 steps in one day to unlock this reward.", condition: RewardCondition(type: "stepsTaken", value: 25000)),
                           Reward(title: "Lion", description: "Walk 30,000 steps in one day to unlock this reward.", condition: RewardCondition(type: "stepsTaken", value: 30000)),
                           Reward(title: "Skibbidy Sigma", description: "Walk 50,000 steps in one day to unlock this reward.", condition: RewardCondition(type: "stepsTaken", value: 50000))
            ]
 
            for reward in initialRewards {
                do {
                    try self?.db.collection("rewards").document(reward.id).setData(from: reward)
                    print("Reward \(reward.title) initialized.")
                } catch {
                    print("Error initializing reward \(reward.title): \(error.localizedDescription)")
                }
            }
        }
    }
}


