//
//  Custom3DAnnotation.swift
//  TreasureHunt
//
//  Created by Adam Michenka on 25.01.2025.
//

import Foundation
import SwiftUI
import SceneKit
import MapKit

struct Custom3DAnnotation: View {
    var coordinate: CLLocationCoordinate2D
    var direction: Double
    
    var body: some View {
        SceneKitView(scene: createShipScene(), direction: direction)
            .frame(width: 200, height: 200)
    }
    
    private func createShipScene() -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor.clear
        
        if let shipScene = SCNScene(named: "ship.usdz") {
            if let shipNode = shipScene.rootNode.childNodes.first {
                let boundingBox = shipNode.boundingBox
                let boundingSize = SCNVector3(
                    boundingBox.max.x - boundingBox.min.x,
                    boundingBox.max.y - boundingBox.min.y,
                    boundingBox.max.z - boundingBox.min.z
                )
                shipNode.pivot = SCNMatrix4MakeTranslation(
                    (boundingBox.max.x + boundingBox.min.x) / 2,
                    (boundingBox.max.y + boundingBox.min.y) / 2,
                    (boundingBox.max.z + boundingBox.min.z) / 2
                )
                let maxDimension: Float = 1.0
                let scale = maxDimension / max(boundingSize.x, max(boundingSize.y, boundingSize.z))
                
                shipNode.scale = SCNVector3(scale, scale, scale)
                shipNode.eulerAngles = SCNVector3(0, 0, 0)
                scene.rootNode.addChildNode(shipNode)
            }
        }
        return scene
    }
}

struct SceneKitView: UIViewRepresentable {
    let scene: SCNScene
    let direction: Double
    
    func makeUIView(context: Context) -> SCNView {
        let sceneView = SCNView(frame: .zero)
        sceneView.scene = scene
        sceneView.backgroundColor = .clear
        sceneView.allowsCameraControl = false
        sceneView.autoenablesDefaultLighting = true
        
        let camera = SCNCamera()
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 2, 2)
        cameraNode.eulerAngles = SCNVector3(-Float.pi/6, 0, 0)
        scene.rootNode.addChildNode(cameraNode)
        
        return sceneView
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {
        if let shipNode = uiView.scene?.rootNode.childNodes.first {
            let rotation = direction * Double.pi / 180.0
            SCNTransaction.begin()
            SCNTransaction.animationDuration = 0.5
            shipNode.eulerAngles = SCNVector3(0, 0, Float(-rotation + Double.pi))
            SCNTransaction.commit()
        }
    }
}
