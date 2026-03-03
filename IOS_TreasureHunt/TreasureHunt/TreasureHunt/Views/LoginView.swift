//
//  loginView.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 26.11.2024.
//

import Foundation
import SwiftUI
 
struct LoginView: View {
    @StateObject var viewModel: AuthViewModel
 
    var body: some View {
        ZStack {
            Color.secondary
                .ignoresSafeArea()
            

            VStack(spacing: 20) {
                Text("Login")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            
                
                UnderlinedTextField(placeholder: "Email", text: $viewModel.email)
                
                UnderlinedSecureField(placeholder: "Password", text: $viewModel.password)
     
                Button("Login") {
                    viewModel.login()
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
