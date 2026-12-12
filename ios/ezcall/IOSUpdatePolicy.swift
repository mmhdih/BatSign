import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Deployment endpoints from the app's Info.plist. They come from build settings, so each fork or
/// distribution points at its own servers. An empty, missing or unexpanded value turns the feature off.
enum BatSignConfiguration {
    static let pushServerKey = "BatSignPushServer"
    static let updatePolicyKey = "BatSignUpdatePolicyURL"
    static let testFlightKey = "BatSignTestFlightURL"

    /// Returns an HTTPS URL for a configured Info.plist value, or nil when the feature is not configured.
    static func configuredURL(_ value: Any?) -> URL? {
        guard let raw = (value as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty,
              !raw.contains("$("), let url = URL(string: raw), url.scheme?.lowercased() == "https",
              let host = url.host, !host.isEmpty else { return nil }
        return url
    }

    /// The device registration endpoint for a configured push server base URL.
    static func pushDeviceEndpoint(server: URL?) -> URL? {
        guard let server else { return nil }
        let path = server.path.hasSuffix("/") ? String(server.path.dropLast()) : server.path
        if path.hasSuffix("/v1/device") { return server }
        return server.appendingPathComponent("v1").appendingPathComponent("device")
    }

    static func infoURL(_ key: String) -> URL? {
        configuredURL(Bundle.main.object(forInfoDictionaryKey: key))
    }

    static var pushDeviceURL: URL? { pushDeviceEndpoint(server: infoURL(pushServerKey)) }
    static var updatePolicyURL: URL? { infoURL(updatePolicyKey) }
    static var testFlightURL: URL? { infoURL(testFlightKey) }

    /// APNs environment that issued this build's VoIP token: "sandbox" for Debug builds and other
    /// development-signed builds, "production" for App Store, TestFlight and ad hoc builds.
    static let apnsEnvironment: String = {
        #if DEBUG
        return "sandbox"
        #else
        let profile = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision")
            .flatMap { try? Data(contentsOf: $0) }
        return BatSignConfiguration.environment(provisioningProfile: profile)
        #endif
    }()

    static func environment(provisioningProfile: Data?) -> String {
        guard let provisioningProfile, let text = String(data: provisioningProfile, encoding: .isoLatin1),
              text.range(of: #"<key>aps-environment</key>\s*<string>development</string>"#,
                         options: .regularExpression) != nil else { return "production" }
        return "sandbox"
    }
}

struct IOSUpdatePolicy: Decodable {
    /// The configured TestFlight page, or the TestFlight app when no page is configured.
    static var testFlightURL: URL { BatSignConfiguration.testFlightURL ?? URL(string: "itms-beta://")! }
    private static var policyURL: URL? { BatSignConfiguration.updatePolicyURL }
    static let installedBuild = (Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String).flatMap { Int($0) }
    static let minimumBuildKey = "ezcall.minimumSupportedBuild"
    private static let updatedAtKey = "ezcall.minimumSupportedBuildCheckedAt"

    let minimumSupportedBuild: Int

    static func requiresUpdate(installedBuild: Int?, minimumSupportedBuild: Int) -> Bool {
        guard let installedBuild, installedBuild > 0 else { return false }
        return installedBuild < minimumSupportedBuild
    }

    static func decodeMinimumSupportedBuild(from data: Data) -> Int? {
        guard let policy = try? JSONDecoder().decode(Self.self, from: data),
              policy.minimumSupportedBuild >= 0 else { return nil }
        return policy.minimumSupportedBuild
    }

    @MainActor static var requiresCachedUpdate: Bool {
        guard policyURL != nil else { return false }
        return requiresUpdate(installedBuild: installedBuild,
                              minimumSupportedBuild: UserDefaults.standard.integer(forKey: minimumBuildKey))
    }

    @MainActor static func requiresUpdateForExternalAction() async -> Bool {
        guard policyURL != nil else { return false }
        let lastCheck = UserDefaults.standard.double(forKey: updatedAtKey)
        if Date().timeIntervalSince1970 - lastCheck >= 900 {
            await refreshMinimumSupportedBuild()
        }
        return requiresCachedUpdate
    }

    @MainActor static func refreshMinimumSupportedBuild() async {
        guard policyURL != nil else {
            // Without a configured policy, a minimum cached from an earlier configuration must not lock the app.
            UserDefaults.standard.removeObject(forKey: minimumBuildKey)
            UserDefaults.standard.removeObject(forKey: updatedAtKey)
            return
        }
        guard let minimum = await fetchMinimumSupportedBuild(), !Task.isCancelled else { return }
        UserDefaults.standard.set(minimum, forKey: minimumBuildKey)
        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: updatedAtKey)
    }

    private static func fetchMinimumSupportedBuild() async -> Int? {
        #if DEBUG && targetEnvironment(simulator)
        if ProcessInfo.processInfo.arguments.contains("--ui-testing-offline") { return nil }
        #endif
        guard let policyURL else { return nil }
        let request = URLRequest(url: policyURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 5)
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let response = response as? HTTPURLResponse, response.statusCode == 200,
              response.url == policyURL else { return nil }
        return decodeMinimumSupportedBuild(from: data)
    }
}
