import Foundation

@main
struct UpdatePolicyCheck {
    static func main() throws {
        let shippedPolicy = try Data(contentsOf: URL(fileURLWithPath: "docs/ios-update.json"))
        precondition(IOSUpdatePolicy.decodeMinimumSupportedBuild(from: shippedPolicy) != nil)
        precondition(IOSUpdatePolicy.requiresUpdate(installedBuild: 47, minimumSupportedBuild: 48))
        precondition(!IOSUpdatePolicy.requiresUpdate(installedBuild: 48, minimumSupportedBuild: 48))
        precondition(!IOSUpdatePolicy.requiresUpdate(installedBuild: 49, minimumSupportedBuild: 48))
        precondition(!IOSUpdatePolicy.requiresUpdate(installedBuild: 47, minimumSupportedBuild: 0))
        precondition(!IOSUpdatePolicy.requiresUpdate(installedBuild: nil, minimumSupportedBuild: 48))
        let update = Data(#"{"minimumSupportedBuild":48}"#.utf8)
        precondition(IOSUpdatePolicy.decodeMinimumSupportedBuild(from: update) == 48)
        for invalid in [#"{}"#, #"{"minimumSupportedBuild":-1}"#, #"{"minimumSupportedBuild":"48"}"#] {
            precondition(IOSUpdatePolicy.decodeMinimumSupportedBuild(from: Data(invalid.utf8)) == nil)
        }

        // Deployment endpoints come from Info.plist build settings; anything unset turns the feature off.
        let unsetValues: [Any?] = [nil, "", "  ", "$(BATSIGN_PUSH_SERVER)", "http://push.example.com", "not a url", 42]
        for unset in unsetValues {
            precondition(BatSignConfiguration.configuredURL(unset) == nil)
        }
        let server = BatSignConfiguration.configuredURL(" https://push.example.com ")
        precondition(server?.absoluteString == "https://push.example.com")
        precondition(BatSignConfiguration.pushDeviceEndpoint(server: server)?.absoluteString == "https://push.example.com/v1/device")
        let nested = BatSignConfiguration.configuredURL("https://example.com/push/")
        precondition(BatSignConfiguration.pushDeviceEndpoint(server: nested)?.absoluteString == "https://example.com/push/v1/device")
        let full = BatSignConfiguration.configuredURL("https://example.com/v1/device")
        precondition(BatSignConfiguration.pushDeviceEndpoint(server: full)?.absoluteString == "https://example.com/v1/device")
        precondition(BatSignConfiguration.pushDeviceEndpoint(server: nil) == nil)
        precondition(BatSignConfiguration.environment(provisioningProfile: nil) == "production")
        let development = Data("<dict>\n\t<key>aps-environment</key>\n\t<string>development</string>".utf8)
        precondition(BatSignConfiguration.environment(provisioningProfile: development) == "sandbox")
        let production = Data("<key>aps-environment</key><string>production</string>".utf8)
        precondition(BatSignConfiguration.environment(provisioningProfile: production) == "production")
    }
}
