import SwiftUI

struct SimLinePicker: View {
    let routes: RelayController.SimRoutes?
    let calls: Bool
    @Binding var selected: Int?

    static func canUse(_ routes: RelayController.SimRoutes?, calls: Bool, selected: Int?) -> Bool {
        if let id = selected {
            return routes?.available(calls: calls).contains(where: { $0.id == id }) == true
        }
        if calls { return routes?.canUseCallDefault != false }
        if routes?.defaultLine(calls: false) != nil { return true }
        return (routes?.available(calls: calls).count ?? 0) < 2
    }

    var body: some View {
        if routes != nil || selected != nil {
            let lines = routes?.available(calls: calls) ?? []
            let id = selected
            let line = lines.first { $0.id == id }
            let label = line?.label ?? (id != nil ? ezText("SIM unavailable")
                : Self.canUse(routes, calls: calls, selected: selected) ? ezText("Android default") : ezText("Choose SIM"))
            Menu {
                Button {
                    selected = nil
                } label: {
                    if selected == nil { Label("Default SIM", systemImage: "checkmark") }
                    else { Text("Default SIM") }
                }
                ForEach(routes?.lines ?? []) { line in
                    Button {
                        selected = line.id
                    } label: {
                        if selected == line.id { Label(line.label, systemImage: "checkmark") }
                        else { Text(line.label) }
                    }
                    .disabled(calls && !line.calls)
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "simcard").foregroundStyle(.tint)
                    Text(label).lineLimit(1)
                    Image(systemName: "chevron.down")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .capsuleGlass()
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .menuIndicator(.hidden)
            .disabled(routes?.lines.isEmpty != false)
            .accessibilityLabel(Text("Choose SIM"))
            .accessibilityValue(Text(label))
        }
    }
}

extension View {
    @ViewBuilder
    func capsuleGlass() -> some View {
        if #available(iOS 26, *) {
            glassEffect(.regular.interactive(), in: Capsule())
        } else {
            background(.regularMaterial, in: Capsule())
        }
    }
}
import UIKit

/// Date labels in the style of Phone and Messages.
struct HistoryDeleteSwipe: ViewModifier {
    @Environment(\.layoutDirection) private var layoutDirection
    let action: (() -> Void)?

    func body(content: Content) -> some View {
        let leftSwipeEdge: HorizontalEdge = layoutDirection == .leftToRight ? .trailing : .leading
        content
            .swipeActions(edge: leftSwipeEdge, allowsFullSwipe: true) { deleteButton }
            .swipeActions(edge: leftSwipeEdge == .trailing ? .leading : .trailing, allowsFullSwipe: false) {
                deleteButton
            }
    }

    @ViewBuilder
    private var deleteButton: some View {
        if let action {
            Button(action: action) { Label("Delete", systemImage: "trash") }
                .tint(.red)
        }
    }
}

enum RelayDates {
    private static let clock: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = .autoupdatingCurrent
        formatter.timeZone = .autoupdatingCurrent
        formatter.timeStyle = .short
        return formatter
    }()

    static func time(_ date: Date) -> String { clock.string(from: date) }

    /// Recents and conversation rows: 10:42, Yesterday, Tuesday, 11/20/26.
    static func list(_ date: Date, now: Date = .now) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return time(date) }
        if calendar.isDateInYesterday(date) { return ezText("Yesterday") }
        if withinWeek(date, now: now) { return date.formatted(.dateTime.weekday(.wide).locale(EzcallLanguage.current.locale)) }
        return date.formatted(Date.FormatStyle(date: .numeric, time: .omitted).locale(EzcallLanguage.current.locale))
    }

    /// Day headings for call details and conversation separators: Today, Yesterday, Tuesday, Fri, Nov 20.
    static func day(_ date: Date, now: Date = .now) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return ezText("Today") }
        if calendar.isDateInYesterday(date) { return ezText("Yesterday") }
        if withinWeek(date, now: now) { return date.formatted(.dateTime.weekday(.wide).locale(EzcallLanguage.current.locale)) }
        if calendar.isDate(date, equalTo: now, toGranularity: .year) {
            return date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day().locale(EzcallLanguage.current.locale))
        }
        return date.formatted(.dateTime.month(.abbreviated).day().year().locale(EzcallLanguage.current.locale))
    }

    private static func withinWeek(_ date: Date, now: Date) -> Bool {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: date),
                                           to: calendar.startOfDay(for: now)).day ?? 0
        return (2..<7).contains(days)
    }
}

/// Keeps a phone number left-to-right inside Persian text.
func phoneIsolated(_ value: String) -> String { "\u{2066}\(value)\u{2069}" }

/// Isolates a name or number so it doesn't reorder the right-to-left text around it.
func bidiIsolated(_ value: String) -> String { "\u{2068}\(value)\u{2069}" }

/// A count with the digits of the app's language, such as ۳ in Persian.
func ezNumber(_ value: Int) -> String {
    value.formatted(.number.locale(EzcallLanguage.current.locale))
}

/// The app's name as it appears on the Home Screen.
var batSignAppName: String {
    if let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String, !name.isEmpty { return name }
    if let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String, !name.isEmpty { return name }
    return "Bat Sign"
}

/// A shared contact photo or monogram for calls, contacts and messages.
@MainActor
struct Avatar: View {
    let name: String?
    var size: CGFloat = 40
    /// The phone number whose Contact Photo & Poster should be shown, if one is saved.
    var address: String? = nil
    @ObservedObject private var posters = ContactPosters.shared

    @ViewBuilder var body: some View {
        let photo = address.flatMap { posters.image(for: $0) }
        if let photo {
            Image(uiImage: photo)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
                .accessibilityHidden(true)
        } else {
            let tint = address.flatMap { posters.poster(for: $0)?.color?.color }
            let colors = tint.map { [$0.opacity(0.78), $0] } ?? [Color(white: 0.62), Color(white: 0.46)]
            Group {
                if let initials = Self.initials(name) {
                    Text(verbatim: initials)
                        .font(.system(size: size * 0.4, weight: .semibold))
                        .minimumScaleFactor(0.5)
                        .padding(size * 0.1)
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: size * 0.5))
                }
            }
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom), in: Circle())
            .accessibilityHidden(true)
        }
    }

    static func initials(_ name: String?) -> String? {
        guard let name else { return nil }
        let words = name.split(whereSeparator: \.isWhitespace).filter { $0.first?.isLetter == true }
        guard let first = words.first?.first else { return nil }
        let last = words.count > 1 ? words.last?.first : nil
        return (String(first) + (last.map { String($0) } ?? "")).uppercased()
    }
}

/// A contact card in the style of Phone, for a synced contact or a bare number,
/// reached from Favorites, Recents, Contacts and Messages.
@MainActor
struct ContactCard: View {
    @Environment(\.relaySceneID) private var sceneID
    @ObservedObject var relay: RelayController
    let name: String?
    let numbers: [String]
    var calls: [RelayCall] = []
    var showsMessage = true
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var posters = ContactPosters.shared
    @ObservedObject private var favorites = BatSignFavorites.shared
    @State private var conversation: String?
    @State private var editingPoster = false
    @State private var favoriteProblem = false

    init(relay: RelayController, name: String?, numbers: [String], calls: [RelayCall] = [], showsMessage: Bool = true) {
        self.relay = relay
        self.name = name
        self.numbers = numbers
        self.calls = calls
        self.showsMessage = showsMessage
    }

    private var title: String { name ?? numbers.first ?? ezText("No Name") }
    private var poster: ContactPoster? { numbers.first.flatMap { posters.poster(for: $0) } }
    private var contact: RelayContact? { numbers.first.flatMap { relay.contact(for: $0) } }
    private var rowBackground: Color {
        colorScheme == .dark ? .white.opacity(0.10) : Color(uiColor: .secondarySystemGroupedBackground)
    }

    var body: some View {
        List {
            Section {
                header
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 20, leading: 0, bottom: 12, trailing: 0))
            }

            if !numbers.isEmpty {
                Section {
                    ForEach(numbers, id: \.self) { number in
                        Button { relay.dial(number, sceneID: sceneID) } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Phone").font(.subheadline).foregroundStyle(.primary)
                                    Text(verbatim: phoneIsolated(number)).foregroundStyle(.tint)
                                }
                                Spacer()
                                Image(systemName: "phone.fill")
                                    .foregroundStyle(.tint)
                                    .accessibilityHidden(true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .listRowBackground(rowBackground)
                        .accessibilityLabel(ezText("Call %@", number))
                        .contextMenu {
                            Button { UIPasteboard.general.string = number } label: { Label("Copy", systemImage: "doc.on.doc") }
                            if showsMessage {
                                Button {
                                    conversation = relay.threadAddress(for: number)
                                } label: {
                                    Label("Send Message", systemImage: "message")
                                }
                            }
                        }
                    }
                }
            }

            if !calls.isEmpty {
                Section {
                    Text("Call History")
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                        .listRowBackground(rowBackground)
                    ForEach(calls) { call in
                        HStack(spacing: 12) {
                            Text(call.state == .ended ? ezText(call.historyLabel) : Self.label(call.state))
                                .foregroundStyle(call.historyLabel == "Missed" ? Color.red : Color.primary)
                            if let duration = call.duration, duration > 0 {
                                Text(Duration.seconds(duration).formatted(.time(pattern: .minuteSecond)))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(RelayDates.list(call.timestamp)).foregroundStyle(.secondary)
                        }
                        .font(.subheadline)
                        .accessibilityElement(children: .combine)
                        .listRowBackground(rowBackground)
                    }
                }
            }

            if !numbers.isEmpty {
                Section {
                    let favorite = favorites.isFavorite(contact, numbers: numbers, relay: relay)
                    Button {
                        if !favorites.toggle(contact, name: name ?? "", numbers: numbers, relay: relay) {
                            favoriteProblem = true
                        }
                    } label: {
                        Label(favorite ? LocalizedStringKey("Remove from Favorites") : LocalizedStringKey("Add to Favorites"),
                              systemImage: favorite ? "star.slash" : "star")
                    }
                    .listRowBackground(rowBackground)
                    Button { editingPoster = true } label: {
                        Label("Contact Photo & Poster", systemImage: "person.crop.rectangle")
                    }
                    .listRowBackground(rowBackground)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background { backdrop.ignoresSafeArea() }
        .navigationBarTitleDisplayMode(.inline)
        .ezcallDestination(item: $conversation) { address in
            ConversationView(relay: relay, address: address)
        }
        .sheet(isPresented: $editingPoster) {
            ContactPosterEditor(name: name ?? "", numbers: numbers)
        }
        .alert("Couldn’t save the contact change. Try again.", isPresented: $favoriteProblem) {
            Button("OK", role: .cancel) {}
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            Avatar(name: name, size: 120, address: numbers.first)
                .overlay { Circle().strokeBorder(.white.opacity(0.25), lineWidth: 1) }
            Text(title)
                .font(.largeTitle.weight(poster?.weight.fontWeight ?? .regular))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .accessibilityAddTraits(.isHeader)
            if let number = numbers.first {
                HStack(spacing: 10) {
                    if showsMessage {
                        actionTile("message", systemImage: "message.fill") {
                            conversation = relay.threadAddress(for: number)
                        }
                    }
                    actionTile("call", systemImage: "phone.fill") { relay.dial(number, sceneID: sceneID) }
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
            }
        }
    }

    @ViewBuilder
    private var backdrop: some View {
        if let color = poster?.color?.color {
            LinearGradient(colors: [color.opacity(colorScheme == .dark ? 0.55 : 0.35),
                                    Color(uiColor: .systemGroupedBackground)],
                           startPoint: .top, endPoint: .center)
        } else {
            let colors: [Color] = colorScheme == .dark
                ? [Color(red: 0.40, green: 0.43, blue: 0.52),
                   Color(red: 0.24, green: 0.19, blue: 0.37),
                   Color(red: 0.09, green: 0.07, blue: 0.16)]
                : [.indigo.opacity(0.16), Color(uiColor: .systemGroupedBackground)]
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    static func label(_ state: RelayCall.State) -> String {
        switch state {
        case .ringing: ezText("Ringing")
        case .dialing: ezText("Connecting…")
        case .active: ezText("On Call")
        case .held: ezText("On hold")
        case .ended: ezText("Call")
        }
    }

    /// The rounded quick-action buttons under the name, as in Contacts.
    private func actionTile(_ title: LocalizedStringKey, systemImage: String,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage).font(.title3)
                Text(title).font(.caption.weight(.medium)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(.tint)
            .frame(minWidth: 76, maxWidth: 110, minHeight: 58)
            .background(rowBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

extension RelayController {
    /// Syncs and waits for Android so pull-to-refresh stays visible until the data arrives.
    func refresh() async {
        syncNow()
        let deadline = ContinuousClock.now + .seconds(20)
        while syncing, ContinuousClock.now < deadline {
            do { try await Task.sleep(for: .milliseconds(250)) } catch { return }
        }
    }
}


extension View {
    @ViewBuilder
    func ezcallContentBounce() -> some View {
        if #available(iOS 16.4, *) { scrollBounceBehavior(.basedOnSize) }
        else { self }
    }

    @ViewBuilder
    func ezcallDestination<Item: Hashable, Destination: View>(
        item: Binding<Item?>, @ViewBuilder destination: @escaping (Item) -> Destination
    ) -> some View {
        if #available(iOS 17, *) {
            navigationDestination(item: item, destination: destination)
        } else {
            navigationDestination(isPresented: Binding(
                get: { item.wrappedValue != nil },
                set: { if !$0 { item.wrappedValue = nil } }
            )) {
                if let value = item.wrappedValue { destination(value) }
            }
        }
    }
}

struct EzcallEmptyState: View {
    let title: LocalizedStringKey
    let systemImage: String
    let description: Text?

    init(_ title: LocalizedStringKey, systemImage: String, description: Text? = nil) {
        self.title = title
        self.systemImage = systemImage
        self.description = description
    }

    @ViewBuilder
    var body: some View {
        if #available(iOS 17, *) {
            ContentUnavailableView(title, systemImage: systemImage, description: description)
        } else {
            VStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.largeTitle).foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                Text(title).font(.title2.weight(.semibold))
                if let description { description.font(.body).foregroundStyle(.secondary) }
            }
            .padding(24)
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
        }
    }

    @ViewBuilder
    static func search(text: String) -> some View {
        if #available(iOS 17, *) { ContentUnavailableView.search(text: text) }
        else { EzcallEmptyState("No Results", systemImage: "magnifyingglass") }
    }
}
