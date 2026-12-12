import AudioToolbox
import AVFoundation
import SwiftUI
import UIKit

/// The tint used across the app, chosen in Settings → Personalization, like iPhone's accent colors.
/// The default is the Bat Sign accent: petrol in light mode and mint in dark mode.
enum BatSignAccent: String, CaseIterable, Identifiable, Codable {
    case batSign, jade, blue, indigo, purple, pink, red, orange, yellow, green, teal, graphite

    static let preference = "BatSignAccent"
    static let standard = BatSignAccent.batSign

    /// The colors offered in Personalization. Yellow stays readable for posters saved before the brand colors.
    static let choices: [BatSignAccent] = [.batSign, .jade, .blue, .indigo, .purple, .pink, .red, .orange, .green, .teal, .graphite]

    var id: String { rawValue }

    var uiColor: UIColor {
        switch self {
        case .batSign: BatSignBrand.accent
        case .jade: BatSignBrand.jade
        case .blue: .systemBlue
        case .indigo: .systemIndigo
        case .purple: .systemPurple
        case .pink: .systemPink
        case .red: .systemRed
        case .orange: .systemOrange
        case .yellow: .systemYellow
        case .green: .systemGreen
        case .teal: .systemTeal
        case .graphite: .systemGray
        }
    }

    var color: Color { Color(uiColor: uiColor) }

    var titleKey: String {
        switch self {
        case .batSign: "Bat Sign"
        case .jade: "Jade"
        case .blue: "Blue"
        case .indigo: "Indigo"
        case .purple: "Purple"
        case .pink: "Pink"
        case .red: "Red"
        case .orange: "Orange"
        case .yellow: "Yellow"
        case .green: "Green"
        case .teal: "Teal"
        case .graphite: "Graphite"
        }
    }

    /// A stable color for a contact without a poster, so their call screen keeps the same look.
    static func forName(_ name: String) -> BatSignAccent {
        let palette: [BatSignAccent] = [.blue, .indigo, .purple, .pink, .orange, .green, .teal]
        let sum = name.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        return palette[abs(sum) % palette.count]
    }
}

/// Classic mirrors the Phone app's Favorites, Recents, Contacts and Keypad tabs.
/// Unified combines favorites and recents in one Calls list, as in iOS 26.
enum BatSignPhoneLayout: String, CaseIterable, Identifiable {
    case classic = "Classic", unified = "Unified"

    static let preference = "BatSignPhoneLayout"

    var id: String { rawValue }
}

enum BatSignKeypadPreferences {
    static let sounds = "BatSignKeypadSounds"
    static let haptics = "BatSignKeypadHaptics"

    /// The iPhone dialer's DTMF system sounds, which follow the Ring/Silent switch.
    static func playTone(_ digit: String) {
        let sounds: [String: SystemSoundID] = [
            "0": 1200, "1": 1201, "2": 1202, "3": 1203, "4": 1204, "5": 1205,
            "6": 1206, "7": 1207, "8": 1208, "9": 1209, "*": 1210, "#": 1211
        ]
        if let sound = sounds[digit] { AudioServicesPlaySystemSound(sound) }
    }
}

/// Ringtones for incoming calls shown by CallKit. The raw value is the bundled file name.
enum BatSignRingtone: String, CaseIterable, Identifiable {
    case system = ""
    case signal = "ring-signal.wav"
    case beacon = "ring-beacon.wav"
    case nightWatch = "ring-nightwatch.wav"
    case pulse = "ring-pulse.wav"
    case chime = "ring-chime.wav"

    static let preference = "BatSignRingtone"

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .system: "Default (iPhone)"
        case .signal: "Signal"
        case .beacon: "Beacon"
        case .nightWatch: "Night Watch"
        case .pulse: "Pulse"
        case .chime: "Chime"
        }
    }

    var url: URL? {
        rawValue.isEmpty ? nil : Bundle.main.url(forResource: rawValue, withExtension: nil)
    }

    var isAvailable: Bool { self == .system || url != nil }
}

/// The brand icon set: the default petrol icon, a white one, a mint one and a single-color one.
enum BatSignAppIcon: String, CaseIterable, Identifiable {
    case standard = "Default", light = "Light", mint = "Mint", mono = "Mono"

    var id: String { rawValue }

    /// The name passed to `setAlternateIconName`; nil restores the primary icon.
    var alternateName: String? { self == .standard ? nil : "BatSign" + rawValue }

    var previewName: String { "IconPreview-" + rawValue }

    @MainActor
    static var current: BatSignAppIcon {
        let name = UIApplication.shared.alternateIconName
        return allCases.first { $0.alternateName == name } ?? .standard
    }
}

/// Plays a ringtone sample and releases the audio session when it stops.
@MainActor
final class BatSignTonePreview: ObservableObject {
    @Published private(set) var playing: BatSignRingtone?
    private var player: AVAudioPlayer?
    private var finish: Task<Void, Never>?
    private var activatedSession = false

    /// Previews never take the audio session from a call.
    static var canPlay: Bool {
        let relay = RelayController.shared
        return relay.phoneCall == nil && relay.canPlayKeypadTones
    }

    func play(_ tone: BatSignRingtone) {
        stop()
        guard Self.canPlay, let url = tone.url else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.duckOthers])
            try session.setActive(true)
            activatedSession = true
            let player = try AVAudioPlayer(contentsOf: url)
            player.play()
            self.player = player
            playing = tone
            let length = min(max(player.duration, 1), 12)
            finish = Task { [weak self] in
                try? await Task.sleep(for: .seconds(length))
                guard !Task.isCancelled else { return }
                self?.stop()
            }
        } catch {
            stop()
        }
    }

    func stop() {
        finish?.cancel()
        finish = nil
        player?.stop()
        player = nil
        playing = nil
        if activatedSession {
            activatedSession = false
            if Self.canPlay {
                try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            }
        }
    }
}

/// A wrapping row of color swatches, like the accent colors in iPhone Settings.
@MainActor
struct ColorSwatchPicker: View {
    @Binding var selection: BatSignAccent?
    var allowsNone = false
    @ScaledMetric(relativeTo: .body) private var swatch: CGFloat = 30

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: max(44, swatch + 14)), spacing: 8)], spacing: 8) {
            if allowsNone {
                swatchButton(nil) {
                    Circle()
                        .strokeBorder(Color.secondary, lineWidth: 1.5)
                        .overlay {
                            Image(systemName: "slash.circle")
                                .font(.system(size: swatch * 0.6))
                                .foregroundStyle(.secondary)
                        }
                }
            }
            ForEach(BatSignAccent.choices) { accent in
                swatchButton(accent) { Circle().fill(accent.color) }
            }
        }
        .padding(.vertical, 6)
    }

    private func swatchButton<Swatch: View>(_ accent: BatSignAccent?, @ViewBuilder content face: () -> Swatch) -> some View {
        let selected = selection == accent
        return Button {
            selection = accent
        } label: {
            face()
                .frame(width: swatch, height: swatch)
                .padding(4)
                .overlay {
                    if selected {
                        Circle().strokeBorder(Color.primary.opacity(0.55), lineWidth: 2)
                    }
                }
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(LocalizedStringKey(accent?.titleKey ?? "None")))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Settings → Personalization, laid out like an iPhone Settings page.
@MainActor
struct BatSignPersonalizationSettings: View {
    @ObservedObject var relay: RelayController
    @AppStorage(EzcallAppearance.preference) private var appearance = EzcallAppearance.system
    @AppStorage(BatSignAccent.preference) private var accent = BatSignAccent.standard
    @AppStorage(BatSignRingtone.preference) private var ringtone = BatSignRingtone.system
    @AppStorage(BatSignPhoneLayout.preference) private var layout = BatSignPhoneLayout.classic
    @AppStorage(BatSignKeypadPreferences.sounds) private var keypadSounds = true
    @AppStorage(BatSignKeypadPreferences.haptics) private var keypadHaptics = true

    var body: some View {
        Form {
            Section {
                Picker(selection: $appearance) {
                    ForEach(EzcallAppearance.allCases, id: \.self) { choice in
                        Text(LocalizedStringKey(choice.rawValue)).tag(choice)
                    }
                } label: {
                    Text("Appearance")
                }
                .pickerStyle(.segmented)
            } header: {
                Text("Appearance")
            }

            Section {
                ColorSwatchPicker(selection: Binding(
                    get: { accent },
                    set: { accent = $0 ?? .standard }
                ))
            } header: {
                Text("Accent Color")
            }

            Section {
                NavigationLink {
                    BatSignRingtoneSettings(relay: relay)
                } label: {
                    LabeledContent("Ringtone", value: ezText(ringtone.titleKey))
                }
                .accessibilityIdentifier("personalization.ringtone")
                Toggle("Keypad Sounds", isOn: $keypadSounds)
                Toggle("Haptics", isOn: $keypadHaptics)
            } header: {
                Text("Sounds & Haptics")
            } footer: {
                Text("Keypad sounds follow the Ring/Silent switch.")
            }

            if UIApplication.shared.supportsAlternateIcons {
                Section {
                    BatSignAppIconPicker()
                } header: {
                    Text("App Icon")
                }
            }

            Section {
                Picker(selection: $layout) {
                    Text("Classic").tag(BatSignPhoneLayout.classic)
                    Text("Unified").tag(BatSignPhoneLayout.unified)
                } label: {
                    Text("Phone Layout")
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } header: {
                Text("Phone Layout")
            } footer: {
                Text("Classic shows Favorites, Recents, Contacts and Keypad tabs. Unified shows your favorites above recent calls in one Calls list.")
            }
        }
        .navigationTitle("Personalization")
        .navigationBarTitleDisplayMode(.inline)
    }
}

@MainActor
struct BatSignRingtoneSettings: View {
    @ObservedObject var relay: RelayController
    @AppStorage(BatSignRingtone.preference) private var ringtone = BatSignRingtone.system
    @StateObject private var preview = BatSignTonePreview()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Form {
            Section {
                ForEach(BatSignRingtone.allCases) { tone in
                    Button { select(tone) } label: {
                        HStack(spacing: 12) {
                            Text(LocalizedStringKey(tone.titleKey)).foregroundStyle(.primary)
                            Spacer(minLength: 8)
                            if preview.playing == tone {
                                Image(systemName: "speaker.wave.2.fill")
                                    .foregroundStyle(.secondary)
                                    .accessibilityHidden(true)
                            }
                            if ringtone == tone {
                                Image(systemName: "checkmark")
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(.tint)
                                    .accessibilityHidden(true)
                            }
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!tone.isAvailable)
                    .accessibilityAddTraits(ringtone == tone ? .isSelected : [])
                }
            } footer: {
                Text("Plays when your Android gets a call and iPhone shows the incoming call screen.")
            }
        }
        .navigationTitle("Ringtone")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { preview.stop() }
        .onChange(of: scenePhase) { phase in
            if phase != .active { preview.stop() }
        }
        .onChange(of: relay.phoneCall?.id) { _ in preview.stop() }
    }

    private func select(_ tone: BatSignRingtone) {
        ringtone = tone
        UserDefaults.standard.set(tone.rawValue, forKey: BatSignRingtone.preference)
        relay.applyRingtonePreference()
        preview.play(tone)
    }
}

@MainActor
struct BatSignAppIconPicker: View {
    @State private var current = BatSignAppIcon.current
    @State private var changing = false
    @State private var failed = false
    @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 60

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: iconSize + 20), spacing: 12)], spacing: 14) {
            ForEach(BatSignAppIcon.allCases) { icon in
                let selected = current == icon
                Button { choose(icon) } label: {
                    VStack(spacing: 6) {
                        Image(icon.previewName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: iconSize, height: iconSize)
                            .clipShape(RoundedRectangle(cornerRadius: iconSize * 0.225, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: iconSize * 0.225, style: .continuous)
                                    .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
                            }
                            .padding(3)
                            .overlay {
                                if selected {
                                    RoundedRectangle(cornerRadius: iconSize * 0.225 + 3, style: .continuous)
                                        .strokeBorder(.tint, lineWidth: 2.5)
                                }
                            }
                        Text(LocalizedStringKey(icon.rawValue))
                            .font(.footnote)
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(changing)
                .accessibilityAddTraits(selected ? .isSelected : [])
                .accessibilityIdentifier("appIcon." + icon.rawValue)
            }
        }
        .padding(.vertical, 6)
        .alert("Couldn’t change the app icon. Try again.", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        }
    }

    private func choose(_ icon: BatSignAppIcon) {
        guard icon != current, !changing else { return }
        changing = true
        Task { @MainActor in
            defer { changing = false }
            do {
                try await UIApplication.shared.setAlternateIconName(icon.alternateName)
                current = icon
            } catch {
                current = BatSignAppIcon.current
                failed = true
            }
        }
    }
}
