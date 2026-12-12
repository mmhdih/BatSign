import AVFoundation
import Combine
import SwiftUI
import UIKit

/// The call screen, laid out like iPhone's: the caller's poster behind their name,
/// round controls in a 3 × 2 grid and the red End button at the bottom.
@MainActor
struct InCallView: View {
    @ObservedObject var relay: RelayController
    let callID: UUID
    let minimize: () -> Void
    @ObservedObject private var posters = ContactPosters.shared
    @State private var speaker = false
    @State private var externalRoute = false
    @State private var routeSymbol = "speaker.wave.2.fill"
    @State private var more = false
    @State private var keypad = false
    @State private var typedDigits = ""
    @State private var outputError: String?
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .title) private var preferredControlSize: CGFloat = 76

    private static let keypadRows = ["123", "456", "789", "*0#"]
    private static let keypadLetters: [Character: String] = [
        "2": "ABC", "3": "DEF", "4": "GHI", "5": "JKL", "6": "MNO", "7": "PQRS", "8": "TUV", "9": "WXYZ", "0": "+"
    ]

    var body: some View {
        GeometryReader { geometry in
            if let call = relay.phoneCall, call.id == callID {
                let size = controlSize(for: geometry.size.width)
                ScrollView {
                    VStack(spacing: 0) {
                        header(call)
                        Spacer(minLength: 20)
                        notices(call)
                        Spacer(minLength: 20)
                        if keypad {
                            keypadGrid(size: size)
                                .transition(.opacity)
                        } else {
                            controls(call, size: size)
                                .transition(.opacity)
                        }
                        endRow(call, size: size)
                            .padding(.top, 28)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, max(24, geometry.size.height * 0.06))
                    .padding(.bottom, max(16, geometry.size.height * 0.03))
                    .frame(minHeight: geometry.size.height)
                    .frame(maxWidth: 480)
                    .frame(maxWidth: .infinity)
                }
                .ezcallContentBounce()
            }
        }
        .foregroundStyle(.white)
        .background { backdrop.ignoresSafeArea() }
        .preferredColorScheme(.dark)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: keypad)
        .confirmationDialog("Call options", isPresented: $more) {
            if relay.enhancedCalls, let held = relay.heldRelayCall, held != callID {
                Button("Swap calls") { relay.requestPhoneCallHold(held, held: false) }
            }
            if relay.enhancedCalls, relay.managedCalls[callID]?.state == .active {
                Button("Move audio to Android") {
                    if !relay.controlManagedCall(callID, action: "handset") {
                        outputError = "Couldn’t move the call."
                    }
                }
            }
            Button("Minimize call", action: minimize)
            Button("Cancel", role: .cancel) {}
        }
        .onChange(of: relay.canSendCallTones) { enabled in if !enabled { closeKeypad() } }
        .onAppear(perform: readRoute)
        // Route changes arrive on an audio thread; update the screen on the main thread.
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)
            .receive(on: DispatchQueue.main)) { _ in readRoute() }
    }

    // MARK: Layout

    @ViewBuilder
    private var backdrop: some View {
        if let call = relay.phoneCall, call.id == callID {
            if reduceTransparency && posters.image(for: call.address) == nil {
                Color(white: 0.08)
            } else {
                ContactPosterBackground(poster: posters.poster(for: call.address),
                                        photo: posters.image(for: call.address),
                                        fallback: BatSignAccent.forName(relay.name(for: call.address)).color)
            }
        } else {
            Color.black
        }
    }

    private func header(_ call: RelayController.PhoneCall) -> some View {
        let poster = posters.poster(for: call.address)
        return VStack(spacing: 8) {
            if keypad && !typedDigits.isEmpty {
                Text(verbatim: phoneIsolated(typedDigits))
                    .font(.largeTitle.weight(.light).monospacedDigit())
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .truncationMode(.head)
                    .accessibilityLabel(Text(verbatim: typedDigits))
            } else {
                Text(relay.name(for: call.address))
                    .font(.largeTitle.weight(poster?.weight.fontWeight ?? .light))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                    .shadow(color: .black.opacity(0.25), radius: 4, y: 1)
                    .accessibilityAddTraits(.isHeader)
            }
            statusLine(call)
        }
        .frame(maxWidth: .infinity)
    }

    private func statusLine(_ call: RelayController.PhoneCall) -> some View {
        HStack(spacing: 6) {
            Image("CallProviderIcon")
                .renderingMode(.template)
                .resizable()
                .frame(width: 16, height: 16)
                .accessibilityHidden(true)
            Text(ezText("%@ Audio", batSignAppName))
            Text(verbatim: "·").accessibilityHidden(true)
            if relay.callReconnecting {
                Text("Reconnecting…")
            } else if relay.managedCalls[callID]?.state == .held {
                Text("On hold")
            } else if let date = call.connectedAt {
                Text(date, style: .timer).monospacedDigit().fixedSize()
                if let transport = relay.callTransport(for: callID) {
                    CallTransportIcon(transport: transport)
                        .font(.footnote.weight(.semibold))
                }
            } else {
                Text("Calling…")
            }
        }
        .font(.headline.weight(.regular))
        .foregroundStyle(.white.opacity(0.8))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.updatesFrequently)
    }

    @ViewBuilder
    private func notices(_ call: RelayController.PhoneCall) -> some View {
        VStack(spacing: 10) {
            if call.endFailed {
                Text("Couldn’t end the call. Try again.")
            } else if let outputError {
                Text(ezText(outputError))
            } else if let feedback = relay.feedback {
                Text(ezText(feedback))
            } else if call.connectedAt != nil && !relay.callAudioActive && !relay.callReconnecting {
                Text("Call audio unavailable").foregroundStyle(.white.opacity(0.75))
            }
            if !relay.canEndRelayCall(call.id) {
                Text("End this call on Android.").foregroundStyle(.white.opacity(0.75))
            }
            if relay.activeCall?.test_audio_confirmation == true,
               relay.activeCall.flatMap({ UUID(uuidString: $0.id) }) == callID, call.connectedAt != nil {
                Text("Listen for the beeps, then speak to hear your voice back.")
                Button(relay.testAudioEvidence.heardCue ? LocalizedStringKey("Playback confirmed") : "I heard the beeps") {
                    _ = relay.confirmTestAudio(call.id)
                }
                .buttonStyle(.borderedProminent)
                .disabled(relay.testAudioEvidence.heardCue || !relay.callAudioActive || relay.callReconnecting)
                if relay.testAudioEvidence.supportsEchoReport && relay.testAudioEvidence.heardCue {
                    Button(relay.testAudioEvidence.confirmedEcho ? LocalizedStringKey("Echo confirmed") : "I heard my voice") {
                        relay.confirmTestEcho(call.id)
                    }
                    .buttonStyle(.bordered)
                    .disabled(!relay.testAudioEvidence.canConfirmEcho || !relay.callAudioActive || relay.callReconnecting || relay.muted)
                }
            }
        }
        .font(.callout)
        .multilineTextAlignment(.center)
    }

    /// Phone's 3 × 2 grid, with only the controls a relayed call supports.
    private func controls(_ call: RelayController.PhoneCall, size: CGFloat) -> some View {
        let held = relay.managedHoldState(call.id) == true
        return Grid(horizontalSpacing: 18, verticalSpacing: 22) {
            GridRow {
                audioControl(size)
                control("Mute", "mic.slash.fill", size, selected: relay.muted,
                        enabled: relay.canMutePhoneCall) { relay.togglePhoneCallMute(call.id) }
                control("Keypad", "circle.grid.3x3.fill", size, enabled: relay.canSendCallTones, action: openKeypad)
            }
            GridRow {
                control(held ? "Resume call" : "Hold call", held ? "play.fill" : "pause.fill", size,
                        selected: held, enabled: relay.canHoldPhoneCall(call.id)) {
                    relay.requestPhoneCallHold(call.id, held: !held)
                }
                control("Minimize", "arrow.down.right.and.arrow.up.left", size, action: minimize)
                control("More", "ellipsis", size) { more = true }
            }
        }
    }

    /// With AirPods, Bluetooth or CarPlay connected, Audio opens the system route picker;
    /// otherwise it switches between the receiver and the speaker, as on iPhone.
    @ViewBuilder
    private func audioControl(_ size: CGFloat) -> some View {
        if externalRoute {
            let enabled = relay.canChangeCallOutput
            VStack(spacing: 7) {
                ZStack {
                    controlFace(routeSymbol, size, selected: false)
                        .accessibilityHidden(true)
                    AudioRoutePicker()
                        .frame(width: size, height: size)
                        .clipShape(Circle())
                        .allowsHitTesting(enabled)
                }
                controlTitle("Audio").accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity)
            .opacity(enabled ? 1 : 0.45)
        } else {
            control("Speaker", "speaker.wave.2.fill", size, selected: speaker,
                    enabled: relay.canChangeCallOutput, action: toggleSpeaker)
        }
    }

    private func control(_ title: LocalizedStringKey, _ icon: String, _ size: CGFloat, selected: Bool = false,
                         enabled: Bool = true, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            VStack(spacing: 7) {
                controlFace(icon, size, selected: selected)
                controlTitle(title)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.45)
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }

    private func controlTitle(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .font(.footnote.weight(.medium))
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .multilineTextAlignment(.center)
    }

    /// A selected control turns white with a dark symbol, as on iPhone.
    @ViewBuilder
    private func controlFace(_ icon: String, _ size: CGFloat, selected: Bool) -> some View {
        let symbol = Image(systemName: icon)
            .font(.system(size: size * 0.36, weight: .medium))
            .foregroundStyle(selected ? Color.black : Color.white)
            .frame(width: size, height: size)
            .contentShape(Circle())
        if selected {
            symbol.background(Color.white, in: Circle())
        } else if reduceTransparency {
            symbol.background(Color(white: 0.30), in: Circle())
        } else {
            if #available(iOS 26, *) {
                symbol.glassEffect(.regular.interactive(), in: Circle())
            } else {
                symbol.background(.ultraThinMaterial, in: Circle())
            }
        }
    }

    private func endRow(_ call: RelayController.PhoneCall, size: CGFloat) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            relay.endPhoneCall(call.id)
        } label: {
            Image(systemName: "phone.down.fill")
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: size, height: size)
                .background(Color(uiColor: .systemRed), in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(!relay.canEndRelayCall(call.id))
        .opacity(relay.canEndRelayCall(call.id) ? 1 : 0.45)
        .accessibilityLabel("End Call")
        .frame(maxWidth: .infinity)
        .overlay(alignment: .trailing) {
            if keypad {
                Button("Hide", action: closeKeypad)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.white)
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityLabel("Hide Keypad")
            }
        }
    }

    /// Phone's in-call keypad: keys send DTMF tones to the call on Android.
    private func keypadGrid(size: CGFloat) -> some View {
        Grid(horizontalSpacing: 18, verticalSpacing: 14) {
            ForEach(Self.keypadRows, id: \.self) { row in
                GridRow {
                    ForEach(Array(row), id: \.self) { digit in
                        toneKey(digit, size: size)
                    }
                }
            }
        }
        // Keypads keep their 1-2-3 order in right-to-left languages.
        .environment(\.layoutDirection, .leftToRight)
    }

    private func toneKey(_ digit: Character, size: CGFloat) -> some View {
        Button {
            guard relay.sendCallTone(digit, for: callID) else {
                outputError = "Couldn’t send the tone. Try again."
                closeKeypad()
                return
            }
            typedDigits.append(digit)
            UISelectionFeedbackGenerator().selectionChanged()
        } label: {
            VStack(spacing: 0) {
                Text(verbatim: String(digit))
                    .font(.system(size: size * 0.42, weight: .regular))
                if let letters = Self.keypadLetters[digit] {
                    Text(verbatim: letters)
                        .font(.system(size: size * 0.13, weight: .bold))
                        .tracking(size * 0.02)
                }
            }
            .frame(width: size, height: size)
            .background {
                if reduceTransparency {
                    Circle().fill(Color(white: 0.30))
                } else {
                    Circle().fill(.ultraThinMaterial)
                }
            }
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .accessibilityLabel(Text(verbatim: String(digit)))
    }

    private func controlSize(for width: CGFloat) -> CGFloat {
        let available = (min(width, 480) - 48 - 2 * 18) / 3
        return max(52, min(preferredControlSize, available))
    }

    // MARK: Actions

    private func openKeypad() {
        typedDigits = ""
        keypad = true
    }

    private func closeKeypad() {
        keypad = false
        typedDigits = ""
    }

    private func readRoute() {
        let session = AVAudioSession.sharedInstance()
        let outputs = session.currentRoute.outputs.map(\.portType)
        let inputs = session.availableInputs?.map(\.portType) ?? []
        let wireless: [AVAudioSession.Port] = [.bluetoothHFP, .bluetoothA2DP, .bluetoothLE, .carAudio, .airPlay]
        speaker = outputs.contains(.builtInSpeaker)
        externalRoute = outputs.contains { wireless.contains($0) }
            || inputs.contains { $0 == .bluetoothHFP || $0 == .carAudio }
        if outputs.contains(.carAudio) {
            routeSymbol = "car.fill"
        } else if outputs.contains(where: { wireless.contains($0) || $0 == .headphones }) {
            routeSymbol = "headphones"
        } else if speaker {
            routeSymbol = "speaker.wave.2.fill"
        } else {
            routeSymbol = "iphone"
        }
    }

    private func toggleSpeaker() {
        do {
            try AVAudioSession.sharedInstance().overrideOutputAudioPort(speaker ? .none : .speaker)
            outputError = nil
            readRoute()
        } catch {
            outputError = "Couldn’t change the audio output. Try again."
        }
    }
}
