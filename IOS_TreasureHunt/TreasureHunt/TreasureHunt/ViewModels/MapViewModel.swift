//
//  MapViewModel.swift
//  TreasureHunt
//
//  Created by Adam Michenka on 24.01.2025.
//

import Foundation
import MapKit
import CoreLocation
import _MapKit_SwiftUI
import SwiftUI
import FirebaseAuth


// MapViewModel.swift
class MapViewModel: NSObject, ObservableObject {
    private var timer: Timer?
    @Published var position: MapCameraPosition = .userLocation(fallback: .automatic)
    @Published var userLocation: CLLocationCoordinate2D?
    @Published var isAutoTrackingEnabled = true
    @Published var animatedLocation: CLLocationCoordinate2D?
    @Published var isAdmin: Bool = false
    @Published var zoomLevel: Double = 15.0
    @Published var heading: CLLocationDirection = 0
    @Published var treasures: [Treasure] = []
    @Published var movementDirection: Double = 0
    private var lastLocation: CLLocationCoordinate2D?
    private let collectionRadius: Double = 10
    @Published var collectedTreasureIds: Set<String> = []
    @Published var recentlyCollectedTreasures: [CollectedTreasureInfo] = []
    
    private let db = FirebaseManager.shared.db
    private let locationManager = CLLocationManager()
    
    override init() {
        super.init()
        setupLocationManager()
        checkAdminStatus()
        fetchTreasures()
        fetchCollectedTreasures()
        setupTreasureFetchTimer()
    }
}

// MARK: - Location Manager Setup
extension MapViewModel {
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        locationManager.startUpdatingHeading()
    }
    
    func enableAutoTracking() {
        isAutoTrackingEnabled = true
        if let location = userLocation {
            position = .camera(
                MapCamera(
                    centerCoordinate: location,
                    distance: 1000
                )
            )
        }
    }
    
    func disableAutoTracking() {
        isAutoTrackingEnabled = false
    }
}

// MARK: - Location Manager Delegate
extension MapViewModel: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        userLocation = location.coordinate
        let newCoordinate = location.coordinate
        
        if let lastLocation = lastLocation {
                    let deltaLat = newCoordinate.latitude - lastLocation.latitude
                    let deltaLon = newCoordinate.longitude - lastLocation.longitude
                    
                    let angle = atan2(deltaLon, deltaLat) * (180 / .pi)
                    
                    if deltaLat != 0 || deltaLon != 0 {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            self.movementDirection = angle
                        }
                    }
                }
                
                self.lastLocation = newCoordinate
                self.userLocation = newCoordinate
                
                withAnimation(.easeInOut(duration: 1.0)) {
                    animatedLocation = newCoordinate
                }
        
        checkTreasureCollection(at: location.coordinate)
        withAnimation(.easeInOut(duration: 1.0)) {
            animatedLocation = location.coordinate
        }
        
        if isAutoTrackingEnabled {
            position = .camera(
                MapCamera(
                    centerCoordinate: location.coordinate,
                    distance: 1000,
                    heading: heading
                )
            )
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        DispatchQueue.main.async {
            self.heading = newHeading.trueHeading
            if self.isAutoTrackingEnabled, let userLocation = self.userLocation {
                self.position = .camera(
                    MapCamera(
                        centerCoordinate: userLocation,
                        distance: 1000,
                        heading: self.heading
                    )
                )
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
}

// MARK: - Geocoding
extension MapViewModel {
    func getLocationName(for coordinate: CLLocationCoordinate2D, completion: @escaping (String) -> Void) {
        let geocoder = CLGeocoder()
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        
        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            guard let placemark = placemarks?.first else {
                completion("")
                return
            }
            
            let locationName = [
                placemark.name,
                placemark.thoroughfare,
                placemark.locality,
                placemark.country
            ]
                .compactMap { $0 }
                .joined(separator: ", ")
            
            completion(locationName)
        }
    }
}

// MARK: - Firebase Operations
extension MapViewModel {
    private func checkAdminStatus() {
        guard let userID = Auth.auth().currentUser?.uid else { return }
        
        db.collection("users").document(userID).getDocument { [weak self] document, error in
            if let document = document, document.exists {
                if let isAdmin = document.data()?["admin"] as? Bool {
                    DispatchQueue.main.async {
                        self?.isAdmin = isAdmin
                    }
                }
            }
        }
    }
    
    private func fetchTreasures() {
            db.collection("treasures").addSnapshotListener { [weak self] snapshot, error in
                guard let documents = snapshot?.documents else { return }
                
                self?.treasures = documents.compactMap { document -> Treasure? in
                    if self?.collectedTreasureIds.contains(document.documentID) == true {
                        return nil
                    }
                    
                    let data = document.data()
                    guard
                        let name = data["name"] as? String,
                        let latitude = data["latitude"] as? Double,
                        let longitude = data["longitude"] as? Double,
                        let rarityString = data["rarity"] as? String,
                        let typeString = data["type"] as? String,
                        let rarity = TreasureRarity(rawValue: rarityString),
                        let type = TreasureType(rawValue: typeString)
                    else { return nil }
                    
                    let locationName = data["locationName"] as? String ?? ""
                    
                    return Treasure(
                        id: document.documentID,
                        name: name,
                        latitude: latitude,
                        longitude: longitude,
                        locationName: locationName,
                        rarity: rarity,
                        type: type
                    )
                }
            }
        }
    
    private func fetchCollectedTreasures() {
            guard let userID = Auth.auth().currentUser?.uid else { return }
            
            db.collection("users").document(userID).getDocument { [weak self] document, error in
                if let document = document, document.exists {
                    let items = document.data()?["items"] as? [[String: Any]] ?? []
                    let collectedIds = items.compactMap { $0["id"] as? String }
                    DispatchQueue.main.async {
                        self?.collectedTreasureIds = Set(collectedIds)
                    }
                }
            }
        }
    
    private func setupTreasureFetchTimer() {
            let calendar = Calendar.current
            let now = Date()
            let nextMinute = calendar.date(bySetting: .second, value: 0, of: calendar.date(byAdding: .minute, value: 1, to: now)!)!
            let secondsUntilNextMinute = nextMinute.timeIntervalSince(now)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + secondsUntilNextMinute) { [weak self] in
                self?.fetchTreasures()
                self?.timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
                    self?.fetchTreasures()
                }
            }
        }
}

// MARK: - Treasure Operations
extension MapViewModel {
    func addTreasure(name: String, coordinate: CLLocationCoordinate2D, rarity: TreasureRarity, type: TreasureType) {
        getLocationName(for: coordinate) { [weak self] locationName in
            let treasure = Treasure(
                name: name,
                latitude: coordinate.latitude,
                longitude: coordinate.longitude,
                locationName: locationName,
                rarity: rarity,
                type: type
            )
            
            self?.db.collection("treasures").document(treasure.id).setData([
                "name": treasure.name,
                "latitude": treasure.latitude,
                "longitude": treasure.longitude,
                "locationName": treasure.locationName,
                "rarity": treasure.rarity.rawValue,
                "type": treasure.type.rawValue
            ])
        }
    }
    
    func checkTreasureCollection(at location: CLLocationCoordinate2D) {
            guard let userID = Auth.auth().currentUser?.uid else { return }
            
            for treasure in treasures {
                let treasureLocation = CLLocation(
                    latitude: treasure.latitude,
                    longitude: treasure.longitude
                )
                let userLocation = CLLocation(
                    latitude: location.latitude,
                    longitude: location.longitude
                )
                
                let distance = userLocation.distance(from: treasureLocation)
                
                if distance <= collectionRadius && !collectedTreasureIds.contains(treasure.id) {
                            collectTreasure(treasure, userID: userID)
                }
            }
        }
    
    
    private func collectTreasure(_ treasure: Treasure, userID: String) {
            collectedTreasureIds.insert(treasure.id)
            
            let userRef = db.collection("users").document(userID)
        
        DispatchQueue.main.async {
                    self.recentlyCollectedTreasures.append(CollectedTreasureInfo(
                        treasure: treasure,
                        collectedAt: Date()
                    ))
                    
                
                }
            
            userRef.getDocument { [weak self] document, error in
                guard let document = document, document.exists else { return }
                
                var items = document.data()?["items"] as? [[String: Any]] ?? []
                
                let newItem: [String: Any] = [
                    "id": treasure.id,
                    "name": treasure.name,
                    "type": treasure.type.rawValue,
                    "rarity": treasure.rarity.rawValue,
                    "collectedAt": Date(),
                    "locationName": treasure.locationName
                ]
                
                items.append(newItem)
                
                userRef.updateData([
                    "items": items
                ]) { [weak self] error in
                    if error == nil {
                        DispatchQueue.main.async {
                            self?.treasures.removeAll { $0.id == treasure.id }
                        }
                    }
                }
            }
        }
}
