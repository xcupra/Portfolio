//
//  introView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 26.11.2024.
//

import Foundation
import SwiftUI

struct IntroView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var isBreathing = false
    @StateObject var homeViewModel: HomeViewModel
    
    var body: some View {
        NavigationView {
            if viewModel.isLoggedIn {
                MainTabView(authViewModel: viewModel)
            } else {
                ZStack {
                    Image("background")
                        .resizable()
                        .ignoresSafeArea()
                        .scaledToFill()
                    
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        Text("Welcome to Treasure Hunt!")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Image("chest")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 300, height: 300)
                            .scaleEffect(isBreathing ? 1.05 : 1.0)
                            .animation(
                                .easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                                value: isBreathing
                            )
                            .onAppear {
                                isBreathing = true
                            }
                        Spacer()
                        
                        NavigationLink(destination: LoginView(viewModel: viewModel)) {
                            Text("Login")
                        }
                        .buttonStyle(MetallicButtonStyle())
                        .padding(.horizontal, 40)
                        
                        NavigationLink(destination: RegisterView(viewModel: viewModel)) {
                            Text("Don't have an account?")
                                .font(.footnote)
                                .underline()
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                                            }
                                            .padding()
                                        }
                                        .navigationBarTitleDisplayMode(.inline)
                                        .toolbarBackground(Color.secondary, for: .navigationBar)
                                        .toolbarColorScheme(.light, for: .navigationBar)
                                    }
                                }
                                .tint(Color.primary)
                            }
                        }
