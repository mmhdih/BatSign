import SwiftUI
import UIKit

/// Bat Sign brand colors from the brand book. The app keeps the iPhone's white system
/// backgrounds, like the Phone app; brand colors appear in the accent, status chips and the mark.
enum BatSignBrand {
    /// #06474A: primary text and brand surfaces.
    static let petrol = UIColor(red: 6.0 / 255, green: 71.0 / 255, blue: 74.0 / 255, alpha: 1)
    /// #8BF1C1: the light wing and emphasis surfaces.
    static let mint = UIColor(red: 139.0 / 255, green: 241.0 / 255, blue: 193.0 / 255, alpha: 1)
    /// #489F83: the second wing and graphic details.
    static let jade = UIColor(red: 72.0 / 255, green: 159.0 / 255, blue: 131.0 / 255, alpha: 1)

    /// Petrol in light mode and mint in dark mode, so the tint keeps its contrast.
    static let accent = UIColor { $0.userInterfaceStyle == .dark ? mint : petrol }
    /// Status chips: petrol on mint in light mode, mint on petrol in dark mode.
    static let chipText = UIColor { $0.userInterfaceStyle == .dark ? mint : petrol }
    static let chipBackground = UIColor { $0.userInterfaceStyle == .dark ? petrol : mint }
}

/// The connection chip from the brand book. The word says the state, so color is never the only cue.
struct BatSignStatusChip: View {
    let connected: Bool
    let title: Text
    var showsProgress = false

    var body: some View {
        HStack(spacing: 5) {
            if showsProgress {
                ProgressView()
                    .controlSize(.mini)
                    .accessibilityHidden(true)
            } else {
                Circle()
                    .fill(connected ? Color(uiColor: BatSignBrand.chipText) : Color.secondary)
                    .frame(width: 6, height: 6)
                    .accessibilityHidden(true)
            }
            title
                .lineLimit(1)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(connected ? Color(uiColor: BatSignBrand.chipText) : Color.secondary)
        .padding(.horizontal, 9)
        .padding(.vertical, 3)
        .background(connected ? Color(uiColor: BatSignBrand.chipBackground) : Color(uiColor: .tertiarySystemFill),
                    in: Capsule())
        .accessibilityElement(children: .combine)
    }
}
