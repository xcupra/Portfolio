//
//  ARModelView.swift
//  TreasureHunt
//
//  Created by Adam Michenka on 28.01.2025.
//


import SwiftUI
import ARKit
import RealityKit


struct ARModelView: View {
    let modelName: String
    
    var body: some View {
        ARViewContainer(modelName: modelName)
            .edgesIgnoringSafeArea(.all)
    }
}

struct ARViewContainer: UIViewRepresentable {
    let modelName: String
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal, .vertical]
        arView.session.run(config)
        arView.addCoaching()
        return arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {
        if let modelEntity = try? ModelEntity.load(named: modelName) {
            modelEntity.scale = SIMD3<Float>(0.1, 0.1, 0.1)
            let anchorEntity = AnchorEntity(.plane(.horizontal, classification: .any, minimumBounds: .zero))
            anchorEntity.addChild(modelEntity)
            uiView.scene.addAnchor(anchorEntity)
        }

    }
}

extension ARView {
    func addCoaching() {
        let coachingOverlay = ARCoachingOverlayView()
        coachingOverlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        coachingOverlay.goal = .horizontalPlane
        coachingOverlay.session = self.session
        self.addSubview(coachingOverlay)
    }
}
