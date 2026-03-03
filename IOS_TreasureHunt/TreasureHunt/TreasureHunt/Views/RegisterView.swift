//
//  registerView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 26.11.2024.
//

import Foundation
import SwiftUI

struct RegisterView: View {
    @StateObject var viewModel: AuthViewModel
    @State private var confirmPassword = ""

    var body: some View {
        ZStack {
            Color.secondary
                .ignoresSafeArea()
            

            VStack(spacing: 20) {
                Text("Register")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                AppTextField(
                                    placeholder: "Nickname",
                                    text: $viewModel.nickname,
                                    iconSystemName: "person"
                                )

                AppTextField(
                                    placeholder: "Email",
                                    text: $viewModel.email,
                                    iconSystemName: "envelope",
                                    keyboardType: .emailAddress
                                )

                                AppSecureField(
                                    placeholder: "Password",
                                    text: $viewModel.password,
                                    iconSystemName: "lock"
                                )

                AppSecureField(
                                    placeholder: "Confirm Password",
                                    text: $confirmPassword,
                                    iconSystemName: "lock.shield"
                                )


                Button("Register") {
                    viewModel.register(confirmPassword: confirmPassword)
                }
                .buttonStyle(MetallicButtonStyle())
                
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }
            }
            .padding()
        }
    }
}
