//
//  Inputs.swift
//  TreasureHunt
//
//  Created by Josef Příkaský on 23.01.2025.
//
import SwiftUI

// MARK: - Login input
struct UnderlinedTextField: View {
    var placeholder: String
    @Binding var text: String
 
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundColor(.gray)
                        .font(.system(size: 18))
                }
                TextField("", text: $text)
                    .foregroundColor(.white)
                    .font(.system(size: 18))
            }
            Rectangle()
                .fill(Color.primary)
                .frame(height: 2)
        }
    }
}
 
struct UnderlinedSecureField: View {
    var placeholder: String
    @Binding var text: String
 
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundColor(.gray)
                        .font(.system(size: 18))
                }
                SecureField("", text: $text)
                    .foregroundColor(.white)
                    .font(.system(size: 18))
            }
            Rectangle()
                .fill(Color.primary)
                .frame(height: 2)
        }
    }
}

// MARK: - Registration input
struct AppTextField: View {
    var placeholder: String
    @Binding var text: String
    var iconSystemName: String? = nil
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        HStack {
            if let iconName = iconSystemName {
                Image(systemName: iconName)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundColor(.gray.opacity(0.7))
                }
                
                TextField("", text: $text)
                    .foregroundColor(.white)
                    .autocapitalization(.none)
                    .keyboardType(keyboardType)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.2))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.white.opacity(0.5), lineWidth: 1)
        )
    }
}

struct AppSecureField: View {
    var placeholder: String
    @Binding var text: String
    var iconSystemName: String? = nil
    
    var body: some View {
        HStack {
            if let iconName = iconSystemName {
                Image(systemName: iconName)
                    .foregroundColor(.white.opacity(0.7))
            }
            
            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundColor(.gray.opacity(0.7))
                }
                
                SecureField("", text: $text)
                    .foregroundColor(.white)
                    .autocapitalization(.none)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.2))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.white.opacity(0.5), lineWidth: 1)
        )
    }
}

// MARK: - Map input
extension TreasureRarity: Identifiable {
    var id: Self { self }
}

extension TreasureType: Identifiable {
    var id: Self { self }
}


struct CustomPickerView<T: CaseIterable & Identifiable & Hashable>: View {
    let title: String
    @Binding var selection: T
    let displayText: (T) -> String
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("\(title):")
                .font(.headline)
                .foregroundColor(.white)
            Menu {
                Picker(title, selection: $selection) {
                    ForEach(Array(T.allCases), id: \.id) { item in
                        Text(displayText(item))
                            .tag(item)
                    }
                }
            } label: {
                HStack {
                    Text(displayText(selection))
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(8)
                .background(Color(hex: "38304B"))
                .cornerRadius(8)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
