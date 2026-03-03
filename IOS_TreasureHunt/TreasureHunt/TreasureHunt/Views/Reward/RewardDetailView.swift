//
//  RewardDetailView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 26.01.2025.
//
 
import Foundation
import SwiftUI
 
struct RewardDetailView: View {
    let reward: Reward
 
    var body: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()
 
            VStack(spacing: 20) {
                MedalView(reward: reward)
                                    .padding(.top, 40)
                
                Text(reward.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding()
 
                Text(reward.description)
                    .font(.headline)
                    .foregroundColor(.gray)
                    .padding()
 
          
                Spacer()
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Reward detail")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
    }
}
 
struct MedalView: View {
    @State private var rotation: Double = 0
    @State private var isShowingBack = false
    let reward: Reward

    var body: some View {
        VStack {
            ZStack {
                let medalColor = getMedalColor(for: reward)
                let medalShape = getShape(for: reward)

                medalShape
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [medalColor.opacity(0.5), medalColor.opacity(0.2)]),
                            center: .center,
                            startRadius: 100,
                            endRadius: 250
                        )
                    )
                    .frame(width: 260, height: 260)
                    .overlay(
                        Circle()
                            .stroke(medalColor.opacity(0.8), lineWidth: 4)
                            .blur(radius: 2)
                    )

                medalShape
                    .fill(
                        LinearGradient(
                            colors: [medalColor, medalColor.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 240, height: 240)
                    .overlay(
                        Circle()
                            .stroke(medalColor.opacity(0.5), lineWidth: 3)
                    )
                    .shadow(color: Color.black.opacity(0.4), radius: 10, x: 0, y: 5)

                medalShape
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [medalColor.opacity(0.9), medalColor]),
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 200, height: 200)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                    )


                VStack {
                    if !isShowingBack {
                        Text(formatTitle(reward.title))
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .shadow(color: Color.black.opacity(0.4), radius: 2, x: 1, y: 1)
                    } else {
                        VStack(spacing: 8) {
                            Text(getReadableConditionType(forType: reward.condition.type))
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.8))

                            Text("\(reward.condition.value)")
                                .font(.title3)
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                        }
                        .scaleEffect(x: -1, y: 1)
                    }
                }
            }
            .rotation3DEffect(
                Angle(degrees: rotation),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.3
            )
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let delta = value.translation.width * 0.3
                        withAnimation(.easeInOut(duration: 0.5)) {
                            rotation += delta

                            isShowingBack = abs(rotation.truncatingRemainder(dividingBy: 360)) > 90 &&
                                            abs(rotation.truncatingRemainder(dividingBy: 360)) < 270
                        }
                    }
            )
        }
    }
    
    func getReadableConditionType(forType type: String) -> String {
            switch type {
            case "steps":
                return "Lifetime Steps"
            case "stepsTaken":
                return "Steps Taken"
            default:
                return "Steps"
            }
        }

    func getMedalColor(for reward: Reward) -> Color {
        switch reward.condition.type {
        case "steps":
            return getStepsMedalColor(value: reward.condition.value)
        case "stepsTaken":
            return getStepsTakenMedalColor(value: reward.condition.value)
        default:
            return Color.gray 
        }
    }

    func getStepsMedalColor(value: Int) -> Color {
        switch value {
        case ...10_000:
            return Color.bronze
        case ...100_000:
            return Color.silver
        case ...500_000:
            return Color.gold
        case ...1_000_000:
            return Color.platinum
        case ...2_000_000:
            return Color.emerald
        default:
            return Color.amethyst
        }
    }

    func getStepsTakenMedalColor(value: Int) -> Color {
        switch value {
        case ...5_000:
            return Color.bronze
        case ...10_000:
            return Color.silver
        case ...15_000:
            return Color.gold
        case ...20_000:
            return Color.platinum
        case ...25_000:
            return Color.emerald
        case ...30_000:
            return Color.ruby
        default:
            return Color.amethyst
        }
    }
    
    func formatTitle(_ title: String) -> String {
        if title.count > 8 {
            let midIndex = title.index(title.startIndex, offsetBy: title.count / 2)
            let firstPart = title[..<midIndex]
            let secondPart = title[midIndex...]
            return "\(firstPart)\n\(secondPart)"
        } else {
            return title
        }
    }
    
    func getShape(for reward: Reward) -> AnyShape {
        switch reward.condition.type {
        case "steps":
            switch reward.condition.value {
            case ...10_000:
                return AnyShape(Circle())
            case ...100_000:
                return AnyShape(Circle())
            case ...500_000:
                return AnyShape(DiamondShape())
            case ...1_000_000:
                return AnyShape(HexagonShape())
            default:
                return AnyShape(StarShape())
            }
        case "stepsTaken":
            switch reward.condition.value {
            case ...5_000:
                return AnyShape(Circle())
            case ...10_000:
                return AnyShape(Circle())
            case ...15_000:
                return AnyShape(DiamondShape())
            case ...20_000:
                return AnyShape(HexagonShape())
            default:
                return AnyShape(StarShape())
            }
        default:
            return AnyShape(Circle())
        }
    }

}


extension Color {
    static let bronze = Color(red: 205/255, green: 127/255, blue: 50/255)
    static let silver = Color(red: 192/255, green: 192/255, blue: 192/255)
    static let gold = Color(red: 255/255, green: 215/255, blue: 0/255)
    static let platinum = Color(red: 229/255, green: 228/255, blue: 226/255)
    static let emerald = Color(red: 80/255, green: 200/255, blue: 120/255)
    static let ruby = Color(red: 224/255, green: 17/255, blue: 95/255)
    static let amethyst = Color(red: 153/255, green: 102/255, blue: 204/255)
}



struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let starPoints = 5
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        
        for i in 0..<starPoints * 2 {
            let angle = CGFloat(i) * .pi / CGFloat(starPoints)
            let pointRadius = i % 2 == 0 ? radius : radius / 2
            let point = CGPoint(
                x: center.x + pointRadius * cos(angle),
                y: center.y + pointRadius * sin(angle)
            )
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

struct DiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        path.move(to: CGPoint(x: width / 2, y: 0))
        path.addLine(to: CGPoint(x: width, y: height / 2))
        path.addLine(to: CGPoint(x: width / 2, y: height))
        path.addLine(to: CGPoint(x: 0, y: height / 2))
        path.closeSubpath()
        return path
    }
}

struct HexagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let sideLength = width / 2
        path.move(to: CGPoint(x: width / 2, y: 0))
        path.addLine(to: CGPoint(x: width, y: height / 4))
        path.addLine(to: CGPoint(x: width, y: 3 * height / 4))
        path.addLine(to: CGPoint(x: width / 2, y: height))
        path.addLine(to: CGPoint(x: 0, y: 3 * height / 4))
        path.addLine(to: CGPoint(x: 0, y: height / 4))
        path.closeSubpath()
        return path
    }
}





struct AnyShape: Shape {
    private let _path: (CGRect) -> Path

    init<S: Shape>(_ wrapped: S) {
        _path = { rect in
            wrapped.path(in: rect)
        }
    }

    func path(in rect: CGRect) -> Path {
        _path(rect)
    }
}
