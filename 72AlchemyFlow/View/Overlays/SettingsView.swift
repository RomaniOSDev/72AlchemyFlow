//
//  SettingsView.swift
//  72AlchemyFlow
//
//  Settings screen: Rate Us, Privacy, Terms and basic toggles.
//

import SwiftUI
import StoreKit
import UIKit

struct SettingsView: View {
    @State private var soundEnabled: Bool = true
    @State private var hapticsEnabled: Bool = true

    var body: some View {
        NavigationView {
            List {
                Section("Gameplay") {
                    Toggle(isOn: $soundEnabled) {
                        Text("Sound effects")
                    }
                    Toggle(isOn: $hapticsEnabled) {
                        Text("Haptics")
                    }
                }

                Section("Feedback") {
                    Button(action: rateApp) {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                            Text("Rate Alchemy Flow")
                        }
                    }
                }

                Section("Legal") {
                    Button {
                        openURL("https://example.com/privacy-policy")
                    } label: {
                        Text("Privacy Policy")
                    }

                    Button {
                        openURL("https://example.com/terms")
                    } label: {
                        Text("Terms of Use")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AlchemyColors.background.ignoresSafeArea())
            .navigationTitle("Settings")
        }
        .preferredColorScheme(.dark)
    }

    private func openURL(_ string: String) {
        if let url = URL(string: string) {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

#Preview {
    SettingsView()
        .preferredColorScheme(.dark)
}

