//
//  UserWatchViewModel.swift
//  TreasureHunt Watch App
//
//  Created by Kristián Cupra on 29.01.2025.
//

import Foundation
import CoreData


class UserViewModel: ObservableObject {
    private let context: NSManagedObjectContext
    
    @Published var user: User?
    @Published var userEntity: UserEntity?
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    func fetchUser(byId userId: String) -> User? {
        let fetchRequest: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", userId)
        
        do {
            if let userEntity = try context.fetch(fetchRequest).first {
                return mapUserEntityToUser(userEntity)
            } else {
                print("Používateľ s ID \(userId) nebol nájdený.")
                return nil
            }
        } catch {
            print("Chyba pri načítaní používateľa s ID \(userId): \(error.localizedDescription)")
            return nil
        }
    }
    
    private func mapUserEntityToUser(_ entity: UserEntity) -> User {
        let items: [Treasure] = (entity.items as? Set<TreasureEntity>)?.compactMap { item in
            Treasure(
                id: item.id ?? UUID().uuidString,
                name: item.name ?? "",
                latitude: item.latitude,
                longitude: item.longitude,
                locationName: item.locationName ?? "",
                rarity: TreasureRarity(rawValue: item.rarity ?? "common") ?? .common,
                type: TreasureType(rawValue: item.type ?? "chest") ?? .chest
            )
        } ?? []
        
        let rewards: [Reward] = (entity.rewards as? Set<RewardEntity>)?.compactMap { reward in
            Reward(
                id: reward.id ?? UUID().uuidString,
                title: reward.title ?? "",
                description: reward.descr ?? "",
                condition: RewardCondition(
                    type: reward.conditionType ?? "",
                    value: Int(reward.conditionValue)
                )
            )
        } ?? []
        
        return User(
            id: entity.id,
            nickname: entity.nickname ?? "",
            role: entity.role ?? "",
            steps: Int(entity.steps),
            stepsTaken: Int(entity.stepsTaken),
            currentXp: Int(entity.currentXp),
            email: entity.email,
            items: items,
            rewards: rewards
        )
    }
    
    func saveUser(user: User) {
        deleteAllUsers()
        let fetchRequest: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", user.id ?? "")
        
        do {
            let userEntity: UserEntity
            
            if let existingUser = try context.fetch(fetchRequest).first {
                userEntity = existingUser
            } else {
                userEntity = UserEntity(context: context)
                userEntity.id = user.id ?? UUID().uuidString
            }
            
            userEntity.nickname = user.nickname
            userEntity.role = user.role
            userEntity.steps = Int64(user.steps)
            userEntity.stepsTaken = Int64(user.stepsTaken)
            userEntity.currentXp = Int16(user.currentXp)
            userEntity.email = user.email
            
            if let existingItems = userEntity.items as? Set<TreasureEntity> {
                for item in existingItems {
                    context.delete(item)
                }
            }
            
            for treasure in user.items {
                let treasureEntity = TreasureEntity(context: context)
                treasureEntity.id = treasure.id
                treasureEntity.name = treasure.name
                treasureEntity.latitude = treasure.latitude
                treasureEntity.longitude = treasure.longitude
                treasureEntity.locationName = treasure.locationName
                treasureEntity.rarity = treasure.rarity.rawValue
                treasureEntity.type = treasure.type.rawValue
                treasureEntity.items = userEntity
            }
            
            if let existingRewards = userEntity.rewards as? Set<RewardEntity> {
                for reward in existingRewards {
                    context.delete(reward)
                }
            }
            
            for reward in user.rewards {
                let rewardEntity = RewardEntity(context: context)
                rewardEntity.id = reward.id
                rewardEntity.title = reward.title
                rewardEntity.descr = reward.description
                rewardEntity.conditionType = reward.condition.type
                rewardEntity.conditionValue = Int16(reward.condition.value)
                rewardEntity.rewards = userEntity
            }
            
            try context.save()
            self.userEntity = userEntity
            
        } catch {
            print("Chyba pri ukladaní používateľa: \(error.localizedDescription)")
        }
    }
    
    func fetchCurrentUser(byId id: String) {
        let fetchRequest: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", id)
        
        do {
            self.userEntity = try context.fetch(fetchRequest).first
        } catch {
            print("Chyba pri načítaní používateľa: \(error.localizedDescription)")
        }
    }
    
    func loadUserFromConnectorOrCoreData(connector: PhoneConnector) {
        if let user = connector.user {
            deleteAllUsers()
            saveUser(user: user)
        } else if let lastSavedUserId = fetchLastSavedUserId() {
            fetchCurrentUser(byId: lastSavedUserId)
        }
    }
    
    func deleteAllUsers() {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = UserEntity.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try context.execute(deleteRequest)
            try context.save()
        } catch {
            print("Chyba pri odstraňovaní používateľov: \(error.localizedDescription)")
        }
    }
    
    func fetchLastSavedUserId() -> String? {
        let fetchRequest: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "nickname", ascending: false)]
        
        do {
            return try context.fetch(fetchRequest).first?.id
        } catch {
            print("Chyba pri načítaní posledného používateľa: \(error.localizedDescription)")
            return nil
        }
    }
    
    func getRewards() -> [Reward]? {
        guard let rewardsSet = userEntity?.rewards as? Set<RewardEntity> else { return nil }
        return rewardsSet.map { reward in
            Reward(
                id: reward.id ?? UUID().uuidString,
                title: reward.title ?? "",
                description: reward.descr ?? "",
                condition: RewardCondition(
                    type: reward.conditionType ?? "",
                    value: Int(reward.conditionValue)
                )
            )
        }
    }
    
    func getItems() -> [Treasure]? {
        guard let itemsSet = userEntity?.items as? Set<TreasureEntity> else { return nil }
        return itemsSet.map { item in
            Treasure(
                id: item.id ?? UUID().uuidString,
                name: item.name ?? "",
                latitude: item.latitude,
                longitude: item.longitude,
                locationName: item.locationName ?? "",
                rarity: TreasureRarity(rawValue: item.rarity ?? "common") ?? .common,
                type: TreasureType(rawValue: item.type ?? "chest") ?? .chest
            )
        }
    }
}

