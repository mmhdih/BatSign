import SwiftUI

/// Explains that Bat Sign is a fork of EZcall, what the fork changed, and who holds the rights.
struct BatSignAboutView: View {
    private static let changes: [LocalizedStringKey] = [
        "Other apps on the phone with the SIM can no longer fake text messages that get relayed to your other phone.",
        "A paired phone without USSD permission can no longer run codes such as call forwarding.",
        "Nearby Bluetooth devices can no longer block pairing. The phone’s Bluetooth name is shown only while pairing, and the pairing QR code is hidden from screenshots.",
        "Android: fixed background-service crashes, faster reconnection, on-time scheduled texts and better accessibility.",
        "iPhone: no ghost calls from invalid pushes, declining from the Lock Screen always works, forgotten phones no longer wake the iPhone, and AutoFill keeps codes that arrive while it’s locked.",
        "Push server code: one attacker can no longer lock the service for everyone.",
        "A new iPhone interface in the style of the Phone app, with personalization, and the Bat Sign look."
    ]

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(verbatim: "Bat Sign")
                        .font(.title2.bold())
                    Text("Bat Sign is a simple fork of EZcall, the open-source app created by its original developer. The core of the app, including the Bluetooth protocol and most features, is EZcall’s work.")
                }
                .padding(.vertical, 4)
            }

            Section("What this fork fixes and changes") {
                ForEach(Array(Self.changes.enumerated()), id: \.offset) { _, change in
                    Text(change)
                }
            }

            Section {
                Text("All rights to EZcall remain with its original creator. Bat Sign only adds the fixes and changes above and is released under the same MIT License. To support the project financially, donate to EZcall’s original creator.")
                if let ezcall = URL(string: "https://github.com/ehsatn/EZcall") {
                    Link(destination: ezcall) {
                        Label("EZcall on GitHub", systemImage: "arrow.up.right.square")
                    }
                }
                if let batSign = URL(string: "https://github.com/mmhdih/BatSign") {
                    Link(destination: batSign) {
                        Label("Bat Sign on GitHub", systemImage: "arrow.up.right.square")
                    }
                }
            } header: {
                Text("Credits and rights")
            } footer: {
                Text(verbatim: "Bat Sign fork: @mmhdih")
            }
        }
        .navigationTitle("About Bat Sign")
        .navigationBarTitleDisplayMode(.inline)
    }
}
