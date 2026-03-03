import SwiftUI

struct UsersList: View {
    var homeViewModel: HomeViewModel
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationView {
            ZStack {
                Color.background
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    ScrollView {
                        LazyVStack(spacing: 40) {
                            ForEach(homeViewModel.users.indices, id: \.self) { index in
                                ZStack {
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color(hex: "38304B"))
                                        .frame(height: 70)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(Color(hex: "1DFAE2"), lineWidth: 2)
                                        )

                                    HStack(spacing: 20) {
                                        ZStack {
                                            if let base64 = homeViewModel.users[index].profileImageBase64,
                                               let data = Data(base64Encoded: base64),
                                               let uiImage = UIImage(data: data) {
                                                Image(uiImage: uiImage)
                                                    .resizable()
                                                    .scaledToFill()
                                            } else {
                                                Image(systemName: "person.circle.fill")
                                                    .resizable()
                                                    .scaledToFit()
                                                    .foregroundColor(Color(hex: "1DFAE2"))
                                            }
                                        }
                                        .frame(width: 60, height: 60)
                                        .clipShape(Circle())
                                        .offset(y: -35)

                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(homeViewModel.users[index].nickname)
                                                .font(.headline)
                                                .foregroundColor(.white)
                                            Text("\(homeViewModel.users[index].steps.formattedWithSeparator()) steps")
                                                .font(.subheadline)
                                                .foregroundColor(.gray)
                                        }
                                        Spacer()
                                    }
                                    .padding(.horizontal, 20)
                                }
                            }
                        }
                        .padding(.top, 50)
                        .padding(.horizontal, 20)
                    }
                    Spacer()
                }
                .padding()
                .toolbar {
                    ToolbarItem(placement: .principal) {
                        Text("Leader Board")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") {
                            presentationMode.wrappedValue.dismiss()
                        }
                        .foregroundStyle(.red)
                    }
                }
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}

extension Int {
    /// Formats an integer with a thousands separator (e.g., `30,000`).
    func formattedWithSeparator() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}

