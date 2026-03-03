//
//  LocationPickerView.swift
//  TreasureHunt
//
//  Created by Adam Michenka on 25.01.2025.
//

import Foundation
import SwiftUI
import MapKit
import _MapKit_SwiftUI


struct LocationPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCoordinate: CLLocationCoordinate2D
    @StateObject private var locationManager = LocationManager()
    @State private var position: MapCameraPosition
    
    init(selectedCoordinate: Binding<CLLocationCoordinate2D>) {
        self._selectedCoordinate = selectedCoordinate
        self._position = State(initialValue: .region(MKCoordinateRegion(
            center: selectedCoordinate.wrappedValue,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        )))
    }
    
    var body: some View {
        NavigationView {
            MapReader { proxy in
                Map(position: $position, interactionModes: .all) {
                    Marker("Selected Location", coordinate: selectedCoordinate)
                    if let userLocation = locationManager.location?.coordinate {
                        UserAnnotation()
                    }
                }
                .toolbarBackground(Color(hex: "38304B"), for: .navigationBar)
                .toolbarBackground(Color(hex: "38304B"), for: .tabBar)
                .onTapGesture { position in
                    if let coordinate = proxy.convert(position, from: .local) {
                        selectedCoordinate = coordinate
                    }
                }
                .overlay(alignment: .bottomTrailing) {
                    Button(action: {
                        if let userLocation = locationManager.location?.coordinate {
                            selectedCoordinate = userLocation
                            position = .region(MKCoordinateRegion(
                                center: userLocation,
                                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                            ))
                        }
                    }) {
                        Image(systemName: "location.fill")
                            .padding()
                            .background(Color.secondary)
                            .clipShape(Circle())
                            .shadow(radius: 4)
                    }
                    .padding()
                }
            }
            .navigationTitle("Select Location")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Confirm") {
                        dismiss()
                    }
                }
            }
        }
    }
}

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    @Published var location: CLLocation?
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.last
    }
}


