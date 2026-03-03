//
//  MapView.swift
//  TreasureHunt
//
//  Created by Adam Michenka on 24.01.2025.
//

import Foundation
import SwiftUI
import MapKit

struct MapView: View {
    @StateObject var mapViewModel: MapViewModel
    @State private var showAdminPanel = false
    @State private var showToast = false
    @State private var toastMessage = ""
    
    @Namespace var locationsMap
    
    var body: some View {
        ZStack {
            Map(position: $mapViewModel.position, interactionModes: [.pan, .rotate, .zoom, .pitch]) {
                if let location = mapViewModel.animatedLocation {
                    UserAnnotation {
                        ZStack {
                            UserLocationDot()
                            Custom3DAnnotation(
                                coordinate: location,
                                direction: mapViewModel.movementDirection
                            )
                            .scaleEffect(mapViewModel.zoomLevel > 15 ? 1.0 : 0.5)
                            .offset(x: 0, y: -40)
                        }
                    }
                    .annotationTitles(.hidden)
                }
                ForEach(mapViewModel.treasures.filter { !mapViewModel.collectedTreasureIds.contains($0.id) }) { treasure in
                                    MapCircle(
                                        center: CLLocationCoordinate2D(
                                            latitude: treasure.latitude,
                                            longitude: treasure.longitude
                                        ),
                                        radius: 10
                                    )
                                    .foregroundStyle(treasure.rarity.circleColor.opacity(0.3))
                                    .stroke(treasure.rarity.circleColor, lineWidth: 2)
                                }
                ForEach(mapViewModel.recentlyCollectedTreasures) { collectedTreasure in
                                    Annotation("", coordinate: CLLocationCoordinate2D(
                                        latitude: collectedTreasure.treasure.latitude,
                                        longitude: collectedTreasure.treasure.longitude
                                    )) {
                                        TreasureAnnotationView(treasure: collectedTreasure.treasure)
                                            .scaleEffect(mapViewModel.zoomLevel > 15 ? 1.0 : 0.5)
                                    }
                                }
                            }
            .onMapCameraChange { context in
                mapViewModel.zoomLevel = context.camera.distance
            }
            
            .mapStyle(.standard)
            .safeAreaInset(edge: .top) {
                Color.clear.frame(height: 15)
            }
            .safeAreaInset(edge: .trailing) {
                Color.clear.frame(width: 10)
            }
            .mapControls {
                    MapUserLocationButton()
                        .tint(Color.red)
            }
            .onChange(of: mapViewModel.position) { _, newValue in
                mapViewModel.disableAutoTracking()
            }
            .toolbarBackground(Color(hex: "38304B"), for: .navigationBar)
            .toolbarBackground(Color(hex: "38304B"), for: .tabBar)
            VStack {
                if mapViewModel.isAdmin {
                    Button(action: {
                        showAdminPanel = true
                    }) {
                        HStack {
                            Image(systemName: "bitcoinsign")
                            Text("Add Treasure")
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.background)
                                .shadow(radius: 5)
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 25)
                }
                Spacer()

                if showToast {
                    ToastView(
                        message: toastMessage,
                        treasure: mapViewModel.recentlyCollectedTreasures.last!.treasure,
                        isVisible: $showToast
                    )
                    .zIndex(1)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

            }
        }
        .clipShape(UnevenRoundedRectangle(
            cornerRadii: .init(
                topLeading: 50,
                bottomLeading: 0,
                bottomTrailing: 0,
                topTrailing: 50
            )
        ))
        .sheet(isPresented: $showAdminPanel) {
            AdminPanelView(mapViewModel: mapViewModel)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .onChange(of: mapViewModel.recentlyCollectedTreasures) { newValue in
                    guard let lastTreasure = newValue.last else { return }
                    toastMessage = "You collected \(lastTreasure.treasure.name)!"
                    withAnimation {
                        showToast = true
                    }
                }
    }
}

struct UserLocationDot: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.yellow)
                .frame(width: 15, height: 15)
            Circle()
                .stroke(Color.white, lineWidth: 3)
                .frame(width: 21, height: 21)
        }
        .shadow(radius: 8)
    }
}


struct ToastView: View {
    let message: String
    let treasure: Treasure
    @State private var showARView = false
    @State private var offset: CGFloat = 0
    @Binding var isVisible: Bool
    
    var body: some View {
        NavigationLink(destination: ARModelView(modelName: treasure.modelName), isActive: $showARView) {
            HStack {
                Image(treasure.type.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .padding(.trailing, 8)
                
                Text(message)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "arkit")
                    .foregroundColor(.white)
            }
            .padding()
            .background(Color.background.opacity(0.8))
            .cornerRadius(12)
            .shadow(radius: 10)
            .padding(.horizontal, 16)
            .offset(x: offset)
            .gesture(
                DragGesture()
                    .onChanged { gesture in
                        offset = gesture.translation.width
                    }
                    .onEnded { gesture in
                        if abs(offset) > 100 {
                            withAnimation {
                                isVisible = false
                            }
                        } else {
                            withAnimation {
                                offset = 0
                            }
                        }
                    }
            )
        }
    }
}


