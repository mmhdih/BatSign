import AVFoundation
import AVKit
import CryptoKit
import PhotosUI
import SwiftUI
import UIKit

/// Favorites and Contact Posters stay on this iPhone in Application Support,
/// readable after the first unlock so calls can show them while the iPhone is locked.
enum BatSignLocalFiles {
    private static var root: URL? {
        try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                     appropriateFor: nil, create: true)
            .appendingPathComponent("BatSign", isDirectory: true)
    }

    static func directory(_ name: String) throws -> URL {
        guard let root else { throw CocoaError(.fileNoSuchFile) }
        let folder = root.appendingPathComponent(name, isDirectory: true)
        try FileManager.default.createDirectory(
            at: folder, withIntermediateDirectories: true,
            attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication]
        )
        return folder
    }

    static func write(_ data: Data, to url: URL) throws {
        try data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    /// Removes favorites and posters when the user deletes this iPhone's data.
    @MainActor
    static func removeAll() {
        if let root { try? FileManager.default.removeItem(at: root) }
        BatSignFavorites.shared.reset()
        ContactPosters.shared.reset()
    }
}

// MARK: - Favorites

struct BatSignFavorite: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var number: String
    /// The synced contact this favorite belongs to, so stars in Contacts and CarPlay stay in step.
    var contactKey: String?
}

/// The ordered Favorites list. Synced contacts also keep their star in the app's data,
/// which CarPlay and Contacts use.
@MainActor
final class BatSignFavorites: ObservableObject {
    static let shared = BatSignFavorites()

    @Published private(set) var items: [BatSignFavorite] = []
    private var loaded = false

    private init() { loadIfNeeded() }

    private static func file() throws -> URL {
        try BatSignLocalFiles.directory("Favorites").appendingPathComponent("favorites.json")
    }

    func loadIfNeeded() {
        guard !loaded, let file = try? Self.file() else { return }
        guard FileManager.default.fileExists(atPath: file.path) else {
            loaded = true
            return
        }
        // Before the first unlock the file can't be read yet; try again later.
        guard let data = try? Data(contentsOf: file),
              let decoded = try? JSONDecoder().decode([BatSignFavorite].self, from: data) else { return }
        items = decoded
        loaded = true
    }

    private func persist() {
        guard loaded, let file = try? Self.file(), let data = try? JSONEncoder().encode(items) else { return }
        try? BatSignLocalFiles.write(data, to: file)
    }

    func reset() {
        items = []
        loaded = false
    }

    func isFavorite(_ contact: RelayContact?, numbers: [String], relay: RelayController) -> Bool {
        if let contact, !contact.id.hasPrefix("iphone:"), relay.data.isFavorite(contact) { return true }
        let keys = Set(numbers.map(DialLink.addressKey))
        let contactKey = contact?.favoriteKey
        return items.contains { item in
            keys.contains(DialLink.addressKey(item.number)) || (contactKey != nil && item.contactKey == contactKey)
        }
    }

    /// Adds or removes a person, returning false when the change couldn't be saved.
    @discardableResult
    func toggle(_ contact: RelayContact?, name: String, numbers: [String], relay: RelayController) -> Bool {
        loadIfNeeded()
        guard loaded else { return false }
        let synced = contact.flatMap { $0.id.hasPrefix("iphone:") ? nil : $0 }
        if isFavorite(contact, numbers: numbers, relay: relay) {
            let keys = Set(numbers.map(DialLink.addressKey))
            let contactKey = synced?.favoriteKey
            items.removeAll { item in
                keys.contains(DialLink.addressKey(item.number)) || (contactKey != nil && item.contactKey == contactKey)
            }
            persist()
            if let synced, relay.data.isFavorite(synced) { return relay.favoriteContact(synced) }
            return true
        }
        guard let number = numbers.first else { return false }
        return add(synced ?? contact, name: name, number: number, relay: relay)
    }

    /// Adds one number for a person, starring a synced contact as well.
    @discardableResult
    func add(_ contact: RelayContact?, name: String, number: String, relay: RelayController) -> Bool {
        loadIfNeeded()
        guard loaded else { return false }
        let synced = contact.flatMap { $0.id.hasPrefix("iphone:") ? nil : $0 }
        let key = DialLink.addressKey(number)
        guard !items.contains(where: { DialLink.addressKey($0.number) == key }) else { return true }
        if let synced, !relay.data.isFavorite(synced) {
            guard relay.favoriteContact(synced) else { return false }
        }
        items.append(BatSignFavorite(name: name, number: number, contactKey: synced?.favoriteKey))
        persist()
        return true
    }

    func remove(_ ids: Set<UUID>, relay: RelayController) {
        let removed = items.filter { ids.contains($0.id) }
        items.removeAll { ids.contains($0.id) }
        persist()
        for key in Set(removed.compactMap(\.contactKey)) where !items.contains(where: { $0.contactKey == key }) {
            if let contact = relay.data.visibleContacts.first(where: { $0.favoriteKey == key }),
               relay.data.isFavorite(contact) {
                _ = relay.favoriteContact(contact)
            }
        }
    }

    func move(fromOffsets source: IndexSet, toOffset destination: Int) {
        items.move(fromOffsets: source, toOffset: destination)
        persist()
    }

    /// Keeps the list in step with contacts starred or unstarred in Contacts.
    func sync(with relay: RelayController) {
        loadIfNeeded()
        guard loaded else { return }
        var next = items
        for contact in relay.data.visibleContacts {
            let key = contact.favoriteKey
            if relay.data.isFavorite(contact) {
                guard !next.contains(where: { $0.contactKey == key }),
                      let number = Array(Set(contact.numbers)).sorted().first else { continue }
                let numberKey = DialLink.addressKey(number)
                if let index = next.firstIndex(where: { DialLink.addressKey($0.number) == numberKey }) {
                    next[index].contactKey = key
                } else {
                    next.append(BatSignFavorite(name: contact.name, number: number, contactKey: key))
                }
            } else {
                next.removeAll { $0.contactKey == key }
            }
        }
        guard next != items else { return }
        items = next
        persist()
    }
}

@MainActor
struct FavoritesView: View {
    @Environment(\.relaySceneID) private var sceneID
    @ObservedObject var relay: RelayController
    @ObservedObject private var favorites = BatSignFavorites.shared
    @State private var adding = false
    @State private var detail: BatSignFavorite?
    @State private var problem = false

    var body: some View {
        List {
            ForEach(favorites.items) { item in
                row(item)
            }
            .onMove { favorites.move(fromOffsets: $0, toOffset: $1) }
            .onDelete { offsets in
                let ids = Set(offsets.map { favorites.items[$0].id })
                favorites.remove(ids, relay: relay)
            }
        }
        .listStyle(.plain)
        .overlay {
            if favorites.items.isEmpty {
                EzcallEmptyState("No Favorites", systemImage: "star",
                                 description: Text("Add people you call often."))
            }
        }
        .navigationTitle("Favorites")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                if !favorites.items.isEmpty { EditButton() }
                Button { adding = true } label: {
                    Label("Add Favorite", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $adding) {
            NavigationStack {
                ContactNumberPicker(contacts: relay.data.visibleContacts, choose: { contact, number in
                    adding = false
                    if !favorites.add(contact, name: contact.name, number: number, relay: relay) { problem = true }
                }, finish: { _, _ in
                    adding = false
                })
            }
        }
        .ezcallDestination(item: $detail) { item in
            let contact = relay.contact(for: item.number)
            let name = contact.flatMap { $0.name.isEmpty ? nil : $0.name } ?? (item.name.isEmpty ? nil : item.name)
            ContactCard(relay: relay, name: name,
                        numbers: contact.map { Array(Set($0.numbers)).sorted() } ?? [item.number])
        }
        .alert("Couldn’t save the contact change. Try again.", isPresented: $problem) {
            Button("OK", role: .cancel) {}
        }
        .onAppear { favorites.sync(with: relay) }
        .onChange(of: relay.data.favoriteContacts) { _ in favorites.sync(with: relay) }
    }

    private func displayTitle(_ item: BatSignFavorite) -> String {
        if let name = relay.contactName(for: item.number), !name.isEmpty { return name }
        return item.name.isEmpty ? item.number : item.name
    }

    private func row(_ item: BatSignFavorite) -> some View {
        let title = displayTitle(item)
        let named = title != item.number
        return HStack(spacing: 12) {
            Button { relay.dial(item.number, sceneID: sceneID) } label: {
                HStack(spacing: 12) {
                    Avatar(name: named ? title : nil, size: 44, address: item.number)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: named ? title : phoneIsolated(title))
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        HStack(spacing: 4) {
                            Image(systemName: "phone.fill").font(.caption)
                            Text(verbatim: named ? phoneIsolated(item.number) : ezText("Phone"))
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    }
                    Spacer(minLength: 8)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .disabled(!relay.isPaired)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(ezText("Call %@", title))
            .accessibilityAddTraits(.isButton)

            Button { detail = item } label: {
                Image(systemName: "info.circle")
                    .font(.title3)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(ezText("Details for %@", title))
        }
    }
}

/// The favorites row above recent calls in the Unified phone layout.
@MainActor
struct FavoritesStrip: View {
    @Environment(\.relaySceneID) private var sceneID
    @ObservedObject var relay: RelayController
    @ObservedObject private var favorites = BatSignFavorites.shared
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 58

    var body: some View {
        if !favorites.items.isEmpty {
            Section {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 14) {
                        ForEach(favorites.items) { item in
                            let title = relay.contactName(for: item.number) ?? (item.name.isEmpty ? item.number : item.name)
                            Button { relay.dial(item.number, sceneID: sceneID) } label: {
                                VStack(spacing: 6) {
                                    Avatar(name: title == item.number ? nil : title, size: size, address: item.number)
                                    Text(verbatim: bidiIsolated(title))
                                        .font(.caption)
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                        .frame(maxWidth: size + 18)
                                }
                            }
                            .buttonStyle(.plain)
                            .disabled(!relay.isPaired)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(ezText("Call %@", title))
                            .accessibilityAddTraits(.isButton)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                .listRowInsets(EdgeInsets())
            } header: {
                Text("Favorites")
            }
        }
    }
}

// MARK: - Contact Posters

enum BatSignPosterWeight: String, Codable, CaseIterable, Identifiable {
    case light, regular, semibold, bold

    var id: String { rawValue }

    var fontWeight: Font.Weight {
        switch self {
        case .light: .light
        case .regular: .regular
        case .semibold: .semibold
        case .bold: .bold
        }
    }

    var titleKey: String {
        switch self {
        case .light: "Thin"
        case .regular: "Regular"
        case .semibold: "Semibold"
        case .bold: "Bold"
        }
    }
}

/// A contact's photo, background color and name style for the call screen and contact card.
struct ContactPoster: Codable, Equatable {
    var color: BatSignAccent?
    var weight: BatSignPosterWeight = .regular
    var hasPhoto = false
}

/// Posters are saved per phone number. File names are hashes, so numbers aren't stored in plain text.
@MainActor
final class ContactPosters: ObservableObject {
    static let shared = ContactPosters()

    @Published private(set) var revision = 0
    private var index: [String: ContactPoster] = [:]
    private var loaded = false
    private var images: [String: UIImage] = [:]
    private var hashes: [String: String] = [:]

    private static func folder() throws -> URL { try BatSignLocalFiles.directory("Posters") }

    private func hash(_ address: String) -> String {
        let key = DialLink.addressKey(address)
        if let hash = hashes[key] { return hash }
        let hash = SHA256.hash(data: Data(key.utf8)).map { String(format: "%02x", $0) }.joined()
        hashes[key] = hash
        return hash
    }

    private func loadIfNeeded() {
        guard !loaded, let url = try? Self.folder().appendingPathComponent("index.json") else { return }
        guard FileManager.default.fileExists(atPath: url.path) else {
            loaded = true
            return
        }
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([String: ContactPoster].self, from: data) else { return }
        index = decoded
        loaded = true
    }

    private func persistIndex() throws {
        let data = try JSONEncoder().encode(index)
        try BatSignLocalFiles.write(data, to: Self.folder().appendingPathComponent("index.json"))
    }

    func poster(for address: String) -> ContactPoster? {
        guard !address.isEmpty else { return nil }
        loadIfNeeded()
        return index[hash(address)]
    }

    func image(for address: String) -> UIImage? {
        guard poster(for: address)?.hasPhoto == true else { return nil }
        let key = hash(address)
        if let image = images[key] { return image }
        guard let url = try? Self.folder().appendingPathComponent(key + ".jpg"),
              let image = UIImage(contentsOfFile: url.path) else { return nil }
        images[key] = image
        return image
    }

    /// Saves one poster for all of a contact's numbers.
    func save(_ poster: ContactPoster, photo: UIImage?, for numbers: [String]) -> Bool {
        loadIfNeeded()
        guard loaded, !numbers.isEmpty else { return false }
        var poster = poster
        let jpeg = poster.hasPhoto ? photo.flatMap(Self.jpeg) : nil
        poster.hasPhoto = jpeg != nil
        do {
            let folder = try Self.folder()
            for number in numbers {
                let key = hash(number)
                let url = folder.appendingPathComponent(key + ".jpg")
                if let jpeg {
                    try BatSignLocalFiles.write(jpeg, to: url)
                    images[key] = UIImage(data: jpeg)
                } else {
                    try? FileManager.default.removeItem(at: url)
                    images[key] = nil
                }
                index[key] = poster
            }
            try persistIndex()
        } catch {
            revision += 1
            return false
        }
        revision += 1
        return true
    }

    func remove(for numbers: [String]) {
        loadIfNeeded()
        guard loaded else { return }
        let folder = try? Self.folder()
        for number in numbers {
            let key = hash(number)
            index[key] = nil
            images[key] = nil
            if let folder { try? FileManager.default.removeItem(at: folder.appendingPathComponent(key + ".jpg")) }
        }
        try? persistIndex()
        revision += 1
    }

    func reset() {
        index = [:]
        images = [:]
        loaded = false
        revision += 1
    }

    /// A downscaled JPEG keeps posters small on disk and quick to show when a call starts.
    private static func jpeg(_ image: UIImage) -> Data? {
        let longest: CGFloat = 1_400
        let size = image.size
        guard size.width > 0, size.height > 0 else { return nil }
        let scale = min(1, longest / max(size.width, size.height))
        let target = CGSize(width: (size.width * scale).rounded(), height: (size.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
        return resized.jpegData(compressionQuality: 0.82)
    }
}

/// The full-screen backdrop for a contact: their poster photo, else a gradient of their color.
struct ContactPosterBackground: View {
    let poster: ContactPoster?
    let photo: UIImage?
    let fallback: Color

    var body: some View {
        GeometryReader { geometry in
            if let photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .overlay {
                        LinearGradient(colors: [.black.opacity(0.55), .black.opacity(0.10), .black.opacity(0.70)],
                                       startPoint: .top, endPoint: .bottom)
                    }
            } else {
                let color = poster?.color?.color ?? fallback
                LinearGradient(colors: [color, color.opacity(0.55), .black],
                               startPoint: .top, endPoint: .bottom)
                    .overlay(Color.black.opacity(0.25))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Contact Photo & Poster, as in Contacts on iOS 17.
@MainActor
struct ContactPosterEditor: View {
    let name: String
    let numbers: [String]
    @Environment(\.dismiss) private var dismiss
    @State private var poster = ContactPoster()
    @State private var photo: UIImage?
    @State private var item: PhotosPickerItem?
    @State private var loadingPhoto = false
    @State private var started = false
    @State private var failed = false
    @ScaledMetric(relativeTo: .largeTitle) private var previewHeight: CGFloat = 280

    private var existing: Bool { numbers.first.flatMap { ContactPosters.shared.poster(for: $0) } != nil }
    private var displayName: String { name.isEmpty ? (numbers.first ?? ezText("No Name")) : name }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    preview
                        .frame(height: min(previewHeight, 420))
                        .listRowInsets(EdgeInsets())
                }

                Section {
                    PhotosPicker(selection: $item, matching: .images) {
                        Label(photo == nil ? LocalizedStringKey("Choose Photo") : LocalizedStringKey("Change Photo"),
                              systemImage: "photo.on.rectangle")
                    }
                    .disabled(loadingPhoto)
                    if loadingPhoto { ProgressView() }
                    if photo != nil {
                        Button(role: .destructive) {
                            photo = nil
                            item = nil
                            poster.hasPhoto = false
                        } label: {
                            Label("Remove Photo", systemImage: "trash")
                        }
                    }
                } header: {
                    Text("Photo")
                }

                Section {
                    ColorSwatchPicker(selection: $poster.color, allowsNone: true)
                } header: {
                    Text("Background Color")
                }

                Section {
                    Picker(selection: $poster.weight) {
                        ForEach(BatSignPosterWeight.allCases) { weight in
                            Text(LocalizedStringKey(weight.titleKey)).tag(weight)
                        }
                    } label: {
                        Text("Name Style")
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Name Style")
                }

                if existing {
                    Section {
                        Button("Reset Poster", role: .destructive) {
                            ContactPosters.shared.remove(for: numbers)
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle("Contact Photo & Poster")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var saved = poster
                        saved.hasPhoto = photo != nil
                        if ContactPosters.shared.save(saved, photo: photo, for: numbers) {
                            dismiss()
                        } else {
                            failed = true
                        }
                    }
                    .disabled(loadingPhoto || numbers.isEmpty)
                }
            }
            .alert("Couldn’t save the poster. Try again.", isPresented: $failed) {
                Button("OK", role: .cancel) {}
            }
            .onAppear(perform: start)
            .onChange(of: item) { selection in
                Task { await loadPhoto(selection) }
            }
        }
    }

    private var preview: some View {
        ZStack(alignment: .top) {
            ContactPosterBackground(poster: poster, photo: photo,
                                    fallback: BatSignAccent.forName(displayName).color)
            Text(displayName)
                .font(.largeTitle.weight(poster.weight.fontWeight))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .shadow(color: .black.opacity(0.35), radius: 6, y: 2)
                .padding(.horizontal, 20)
                .padding(.top, 36)
        }
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Poster Preview"))
        .accessibilityValue(Text(verbatim: displayName))
    }

    private func start() {
        guard !started else { return }
        started = true
        guard let number = numbers.first, let saved = ContactPosters.shared.poster(for: number) else { return }
        poster = saved
        photo = ContactPosters.shared.image(for: number)
    }

    private func loadPhoto(_ selection: PhotosPickerItem?) async {
        guard let selection else { return }
        loadingPhoto = true
        defer { loadingPhoto = false }
        guard let data = try? await selection.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else {
            failed = true
            return
        }
        photo = image
        poster.hasPhoto = true
    }
}

// MARK: - Call audio route

/// The system route picker, so AirPods, Bluetooth and CarPlay are reachable from the call screen.
/// It draws nothing itself; the call screen shows the Audio button underneath.
struct AudioRoutePicker: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView()
        picker.tintColor = .clear
        picker.activeTintColor = .clear
        picker.backgroundColor = .clear
        picker.prioritizesVideoDevices = false
        picker.accessibilityLabel = ezText("Audio")
        return picker
    }

    func updateUIView(_ picker: AVRoutePickerView, context: Context) {}
}
