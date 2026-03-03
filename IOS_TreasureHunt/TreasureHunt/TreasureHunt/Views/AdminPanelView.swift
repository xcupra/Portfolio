//
//  AdminPanelView.swift
//  TreasureHunt
//
//  Created by Adam Michenka on 25.01.2025.
//

import Foundation
import SwiftUI
import MapKit

struct AdminPanelView: View {
    @ObservedObject var mapViewModel: MapViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var newTreasureName: String = ""
    @State private var showLocationPicker = false
    @State private var selectedCoordinate: CLLocationCoordinate2D
    @State private var locationName: String = ""
    @State private var selectedRarity: TreasureRarity = .common
    @State private var selectedType: TreasureType = .chest
    
    init(mapViewModel: MapViewModel) {
        self.mapViewModel = mapViewModel
        _selectedCoordinate = State(initialValue: mapViewModel.userLocation ??
                                    CLLocationCoordinate2D(latitude: 0, longitude: 0))
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                VStack(spacing: 15) {
                 
                    TextField(
                        "",
                        text: $newTreasureName,
                        prompt: Text("Treasure name")
                            .foregroundColor(.white)
                    )
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: "38304B")))
                    .foregroundColor(.white)
                    .padding(.horizontal, 15)
                    
                    HStack(spacing: 10) {
                        CustomPickerView(
                            title: "Rarity",
                            selection: $selectedRarity
                        ) { $0.display }
                        
                        CustomPickerView(
                            title: "Type",
                            selection: $selectedType
                        ) { $0.display }
                    }
                    .padding(.horizontal)
                    
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Location:")
                            .font(.subheadline)
                            .foregroundColor(.white)
                        Text(locationName.isEmpty ? "Location name not found" : locationName)
                            .font(.caption)
                            .foregroundColor(locationName.isEmpty ? .red : .green)
                        Text(String(format: "%.6f, %.6f",
                                    selectedCoordinate.latitude,
                                    selectedCoordinate.longitude))
                        .font(.caption)
                        .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 0)
                    
                    LocationButton(title: "Select Location on Map", action: {
                        showLocationPicker = true
                    }, isPrimary: false)
                    
                }
                Spacer()
            }
            .background(Color.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text("New Treasure")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        if !newTreasureName.isEmpty {
                            mapViewModel.addTreasure(
                                name: newTreasureName,
                                coordinate: selectedCoordinate,
                                rarity: selectedRarity,
                                type: selectedType
                            )
                            newTreasureName = ""
                            dismiss()
                        }

                    }
                }
            }
            .sheet(isPresented: $showLocationPicker) {
                LocationPickerView(selectedCoordinate: $selectedCoordinate)
            }
            .onAppear {
                updateLocationName()
            }
            .onChange(of: showLocationPicker) { isPresented in
                if !isPresented {
                    updateLocationName()
                }
            }
        }
    }
    
    private func updateLocationName() {
        mapViewModel.getLocationName(for: selectedCoordinate) { name in
            DispatchQueue.main.async {
                locationName = name
            }
        }
    }
}


