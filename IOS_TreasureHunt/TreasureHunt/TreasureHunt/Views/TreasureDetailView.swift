//
//  TreasureDetailView.swift
//  TreasureHunt
//
//  Created by Kristián Cupra on 25.01.2025.
//

import SwiftUI
import SceneKit

struct TreasureDetailView: View {
    var treasure: Treasure
    @State private var isModalPresented = false
    var user: User?
    var body: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 30) {
                    SceneKitModelView(modelName: treasure.modelName)
                        .frame(width: 300, height: 300)
                        .shadow(color: .black.opacity(0.4), radius: 10, x: 0, y: 5)
                    
                    Text(treasure.name)
                        .font(.system(size: 28, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    NavigationLink {
                        ARModelView(modelName: treasure.modelName)
                    } label: {
                        HStack {
                            Image(systemName: "arkit")
                                .font(.system(size: 24))
                                .foregroundColor(.white)
                            Text("View in AR")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.blue.opacity(0.8))
                        )
                        .shadow(color: Color.blue.opacity(0.4), radius: 5, x: 0, y: 3)
                    }
                    
                    VStack(spacing: 15) {
                        if treasure.rarity.rawValue.capitalized.count > 5 || treasure.type.rawValue.capitalized.count > 5 {
                            AttributeCard(
                                title: "Rarity",
                                value: treasure.rarity.rawValue.capitalized,
                                color: treasure.rarity.circleColor,
                                icon: treasure.rarity.emoji
                            )
                            
                            AttributeCard(
                                title: "Type",
                                value: treasure.type.rawValue.capitalized,
                                color: Color.blue.opacity(0.7),
                                icon: treasure.type.emoji
                            )
                            
                        } else {
                            HStack(spacing: 15) {
                                AttributeCard(
                                    title: "Rarity",
                                    value: treasure.rarity.rawValue.capitalized,
                                    color: treasure.rarity.circleColor,
                                    icon: treasure.rarity.emoji
                                )
                                
                                AttributeCard(
                                    title: "Type",
                                    value: treasure.type.rawValue.capitalized,
                                    color: Color.blue.opacity(0.7),
                                    icon: treasure.type.emoji
                                )
                            }
                        }
                        
                        AttributeCard(
                            title: "Location",
                            value: treasure.locationName.isEmpty ? "Unknown" : treasure.locationName,
                            color: Color.green.opacity(0.7),
                            icon: "📍"
                        )
                        
                    }
                    
                    
                    Spacer()
                }
            }
            .padding()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    isModalPresented = true
                }) {
                    Image(systemName: "envelope.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundColor(.primary)
                        .frame(width: 25, height: 25)
                        .foregroundColor(Color.primary)
                }
            }
            
            ToolbarItem(placement: .principal) {
                Text("\(treasure.name)")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
        
        .sheet(isPresented: $isModalPresented) {
            MessageModalView(treasure: treasure, user: user)
        }
    }
}

struct SceneKitModelView: UIViewRepresentable {
    let modelName: String
    @State private var isInteractionEnabled = false
    
    func makeUIView(context: Context) -> SCNView {
        let sceneView = SCNView()
        
        if let scene = SCNScene(named: modelName) {
            sceneView.scene = scene
            
            let topLightNode = SCNNode()
            topLightNode.light = SCNLight()
            topLightNode.light?.type = .omni
            topLightNode.light?.intensity = 300
            topLightNode.position = SCNVector3(x: 0, y: 10, z: 5)
            scene.rootNode.addChildNode(topLightNode)
            
            let frontLightNode = SCNNode()
            frontLightNode.light = SCNLight()
            frontLightNode.light?.type = .omni
            frontLightNode.light?.intensity = 150
            frontLightNode.position = SCNVector3(x: 0, y: 5, z: 15)
            scene.rootNode.addChildNode(frontLightNode)
            
            let bottomLightNode = SCNNode()
            bottomLightNode.light = SCNLight()
            bottomLightNode.light?.type = .omni
            bottomLightNode.light?.intensity = 200
            bottomLightNode.position = SCNVector3(x: 0, y: -5, z: 5)
            scene.rootNode.addChildNode(bottomLightNode)
            
            let cameraNode = SCNNode()
            cameraNode.camera = SCNCamera()
            cameraNode.position = SCNVector3(0, -2.5, 1.5)
            cameraNode.eulerAngles = SCNVector3(1.3, 0, 0)
            scene.rootNode.addChildNode(cameraNode)
            sceneView.pointOfView = cameraNode
            
            if let modelNode = scene.rootNode.childNodes.first {
                
                let fastRotation = SCNAction.rotateBy(x: 0, y: 0, z: .pi * 2, duration: 0.3)
                let mediumRotation = SCNAction.rotateBy(x: 0, y: 0, z: .pi, duration: 0.3)
                let slowRotation = SCNAction.rotateBy(x: 0, y: 0, z: .pi, duration: 0.4)
                let finalRotation = SCNAction.rotateBy(x: 0, y: 0, z: .pi, duration: 0.6)
                let finalRotation2 = SCNAction.rotateBy(x: 0, y: 0, z: .pi, duration: 0.8)
                
                let sequence = SCNAction.sequence([
                    fastRotation,
                    mediumRotation,
                    slowRotation,
                    finalRotation,
                    finalRotation2
                ])
                
                sequence.timingMode = .easeOut
                
                modelNode.runAction(sequence) {
                    DispatchQueue.main.async {
                        self.isInteractionEnabled = true
                    }
                }
            }
        }
        
        sceneView.allowsCameraControl = isInteractionEnabled
        sceneView.backgroundColor = .clear
        
        return sceneView
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {
        uiView.allowsCameraControl = isInteractionEnabled
    }
}


struct AttributeCard: View {
    let title: String
    let value: String
    let color: Color
    let icon: String
    
    var body: some View {
        HStack(spacing: 15) {
            Text(icon)
                .font(.system(size: 30))
                .frame(width: 50, height: 50)
                .background(color.opacity(0.2))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.gray)
                
                Text(value)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.2))
        )
        .shadow(color: color.opacity(0.4), radius: 5, x: 0, y: 3)
    }
}


#Preview {
    SceneKitModelView(modelName: Treasure.preview.type.modelName)
}


