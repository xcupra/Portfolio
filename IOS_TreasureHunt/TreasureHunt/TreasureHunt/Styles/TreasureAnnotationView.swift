//
//  CollectedTreasureAnnotation.swift
//  TreasureHunt
//
//  Created by Adam Michenka on 26.01.2025.
//

import Foundation
import SwiftUI
import SceneKit


struct TreasureAnnotationView: View {
    let treasure: Treasure
    
    var body: some View {
        TreasureSceneKitView(scene: createTreasureScene())
            .frame(width: 200, height: 200)
    }
    
    private func createTreasureScene() -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor.clear
        
        if let treasureScene = SCNScene(named: treasure.type.modelName) {
            if let treasureNode = treasureScene.rootNode.childNodes.first {
                let boundingBox = treasureNode.boundingBox
                let boundingSize = SCNVector3(
                    boundingBox.max.x - boundingBox.min.x,
                    boundingBox.max.y - boundingBox.min.y,
                    boundingBox.max.z - boundingBox.min.z
                )
                treasureNode.pivot = SCNMatrix4MakeTranslation(
                    (boundingBox.max.x + boundingBox.min.x) / 2,
                    (boundingBox.max.y + boundingBox.min.y) / 2,
                    (boundingBox.max.z + boundingBox.min.z) / 2
                )
                let maxDimension: Float = 1.0
                let scale = maxDimension / max(boundingSize.x, max(boundingSize.y, boundingSize.z))
                
                treasureNode.scale = SCNVector3(scale, scale, scale)
                scene.rootNode.addChildNode(treasureNode)
            }
        }
        return scene
    }
}

struct TreasureSceneKitView: UIViewRepresentable {
    let scene: SCNScene
    
    func makeUIView(context: Context) -> SCNView {
        let sceneView = SCNView(frame: .zero)
        sceneView.scene = scene
        sceneView.backgroundColor = .clear
        sceneView.allowsCameraControl = false
        sceneView.autoenablesDefaultLighting = true
        
        let camera = SCNCamera()
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, -1.5, 1)
        cameraNode.eulerAngles = SCNVector3(0.8, 0, 0)
        scene.rootNode.addChildNode(cameraNode)
        
        if let treasureNode = scene.rootNode.childNodes.first {
            let rotateAction = SCNAction.repeatForever(
                SCNAction.rotateBy(x: 0, y: 0, z: 3, duration: 5.0)
            )
            treasureNode.runAction(rotateAction)
        }
        
        return sceneView
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {}
}


extension Treasure {
    static let preview = Treasure(
        name: "Preview Treasure",
        latitude: 50.0,
        longitude: 14.0,
        locationName: "Test Location",
        rarity: .legendary,
        type: .coin
    )
}

#Preview {
    TreasureAnnotationView(treasure: .preview)
}


