//
//  ProfileView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 24.01.2025.
//
//

import SwiftUI
import PhotosUI

struct ProfileView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @ObservedObject var rewardViewModel: RewardViewModel
    @StateObject var profileViewModel = ProfileViewModel()
    @State private var selectedImage: UIImage? = nil
    @State private var selectedPhotoPickerItem: PhotosPickerItem? = nil
    
    @State private var isLoading = true

    var body: some View {
        NavigationView {
            ZStack {
                Color.background
                    .ignoresSafeArea()
                VStack(spacing: 20) {
                    VStack(spacing: 8) {

                        if let userImage = profileViewModel.userProfileImage {
                            Image(uiImage: userImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 150, height: 150)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.primary, lineWidth: 3))
                                .shadow(radius: 5)
                        } else {
                            Image("user")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 150, height: 150)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.primary, lineWidth: 3))
                                .shadow(radius: 5)
                        }


                        PhotosPicker(selection: $selectedPhotoPickerItem, matching: .images) {
                            Text("Change Profile")
                                .foregroundStyle(Color.white)
                        }

                        
                        .onChange(of: selectedPhotoPickerItem) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self),
                                   let uiImage = UIImage(data: data) {
                                    
                                    selectedImage = uiImage
                                    
                                    if let user = authViewModel.activeUser {
                                        profileViewModel.updateProfileImage(for: user, newImage: uiImage) { error in
                                            if let error = error {
                                                print("❌ Error updating profile image: \(error.localizedDescription)")
                                            } else {
                                                Task {
                                                await authViewModel.fetchCurrentUser()
                                                    if let updatedUser = authViewModel.activeUser {
                                                        profileViewModel.loadUserProfile(user: updatedUser)
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Text(authViewModel.activeUser?.nickname ?? "User")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    
                    VStack(spacing: 24) {
                        HStack(spacing: 20) {
                            NavigationLink(destination: TreasuresView(viewModel: TreasuresViewModel(), user: authViewModel.activeUser)) {
                                ProfileButton(iconName: "tray.full.fill", title: "Treasures")
                            }

                            NavigationLink(destination: RewardsView(authViewModel: authViewModel)) {
                                ProfileButton(iconName: "star.fill", title: "Rewards")
                            }
                        }

                        HStack(spacing: 20) {
                            ProgressCircle(steps: authViewModel.activeUser?.stepsTaken ?? 0)
                            NavigationLink(destination: StatisticsView()) {
                                ProfileButton(iconName: "figure.walk", title: "Statistics")
                            }
                        }

                        HStack {
                            let userXP = authViewModel.activeUser?.currentXp ?? 0
                            let statusInfo = getStatusAndNextLevel(for: userXP)
                            
                            ButtonLargeWithDetails(
                                iconName: "rosette",
                                status: statusInfo.status,
                                xp: statusInfo.xpInCurrentLevel,
                                maxXP: statusInfo.maxXP
                            )
                        }
                    }
                    .padding()
                }
                .padding()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        authViewModel.logout()
                    }) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 25, height: 25)
                            .foregroundColor(.red)
                    }
                }
            }
            .onAppear {
                Task {
                    await authViewModel.fetchCurrentUser()
                    if let user = authViewModel.activeUser {
                        profileViewModel.loadUserProfile(user: user)
                        await rewardViewModel.checkAndUnlockRewards(for: user)
                    }
                    isLoading = false
                }
                rewardViewModel.initializeRewards()
            }
        }
    }
}


struct ProgressCircle: View {
    var steps: Int

    private let maxSteps = 10000

    var body: some View {
        let progress = min(Double(steps) / Double(maxSteps), 1.0)
        let circleColor = progress == 1.0 ? Color.green : Color.red

        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(lineWidth: 10)
                    .opacity(0.3)
                    .foregroundColor(circleColor)

                Circle()
                    .trim(from: 0.0, to: progress)
                    .stroke(style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
                    .foregroundColor(circleColor)
                    .rotationEffect(Angle(degrees: -90))

                VStack {
                    Text("\(steps)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("Steps")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .frame(width: 60, height: 60)

            Text("Daily Progress")
                .font(.footnote)
                .fontWeight(.medium)
                .foregroundColor(.white)
        }
        .frame(width: 125, height: 115)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primary, lineWidth: 2)
        )
    }
}

struct ProfileButton: View {
    var iconName: String
    var title: String
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .foregroundColor(.primary)

            Text(title)
                .font(.footnote)
                .fontWeight(.medium)
                .foregroundColor(.white)
        }
        .frame(width: 125, height: 115)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primary, lineWidth: 2)
        )
    }
}

struct ProfileButtonLarge: View {
    var iconName: String
    var title: String
    var action: (() -> Void)? = nil

    var body: some View {
        Button(action: {
            action?()
        }) {
            VStack(spacing: 8) {
                Image(systemName: iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.primary)

                Text(title)
                    .font(.footnote)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
            }
            .frame(width: 270, height: 115)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.primary, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}


import SwiftUI

struct ButtonLargeWithDetails: View {
    var iconName: String
    var status: String
    var xp: Int
    var maxXP: Int

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 16) {
                VStack(spacing: 8) {
                    Image(systemName: iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.primary)

                    Text(status)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity, alignment: .center)

                VStack(spacing: 0) {
                    Text("XP")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.primary)

                    Text("\(xp) / \(maxXP)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding(16)
            .frame(width: 270,height: 115)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.primary, lineWidth: 2)
            )
        }
    }
}

func getStatusAndNextLevel(for xp: Int) -> (status: String, xpInCurrentLevel: Int, maxXP: Int) {
    switch xp {
    case 0..<250:
        return ("Freshman", xp, 250)
    case 250..<1000:
        return ("Intermediate", xp, 1000)
    case 1000..<5000:
        return ("Advanced", xp, 5000)
    case 5000..<10000:
        return ("Expert", xp, 10000)
    case 10000...:
        return ("Legend", xp, xp)
    default:
        return ("Unknown", xp, xp)
    }
}


