# Bat Sign

<img src="docs/assets/batsign-icon.svg" width="128" alt="Bat Sign logo: a signal beam in the night sky carrying a winged phone handset">

**Your Android phone's SIM calls and texts, on your iPhone or a second phone.**

[Download the latest release](https://github.com/mmhdih/BatSign/releases/latest) · [فارسی](README.fa.md) · [Report a problem](https://github.com/mmhdih/BatSign/issues)

Keep the SIM in an Android phone and use your other phone, iPhone or Android, to place and answer calls and to send and read SMS. The two phones talk over Bluetooth Low Energy with end-to-end encryption. Pairing and everyday use need no internet connection and no account.

## What it does

- **Calls:** answer or decline on the second phone and dial out through the Android SIM. On supported Android hardware the call audio plays on the second phone too.
- **SMS:** read and send texts. Up to 5,000 earlier messages are synced.
- **Contacts:** a copy of your Android contacts is kept on the second phone (up to 5,000).
- **Privacy:** call audio, texts and contacts go straight between your own phones and never through a server.

### An iPhone app that feels like Phone

- Favorites, Recents, Contacts, Keypad and Messages tabs laid out like Apple's Phone app.
- The native iPhone incoming-call screen (CallKit) and a Phone-style in-call screen.
- **Personalization:** light or dark appearance, accent color, five ringtones, four app icons, Classic or Unified layout, keypad sounds and haptics, and contact posters.
- English and Persian, following the phone's language.

## Download

Every file is on the [latest release page](https://github.com/mmhdih/BatSign/releases/latest):

| Phone | File | Requires |
|---|---|---|
| Android phone with the SIM (Sender) | `batsign-sender-…-release.apk` | Android 8+ with Bluetooth. Call audio needs Android 13+. |
| Second Android phone (Receiver) | `batsign-receiver-…-release.apk` | Android 10+ |
| iPhone | `BatSign-iPhone-…-free.ipa` | iOS 17+ |

If the second phone is an iPhone, you do not need the Android Receiver.

## Install on Android

1. Download and open the APK on the phone that will use it. Allow installs from that source if Android asks.
2. If the original EZcall app is installed, uninstall it first. Bat Sign is signed with a different key, so Android will not install over it.
3. Later versions are offered and installed from inside the app.

## Install on iPhone for free

This is for installing on your own phone and needs no paid Apple Developer account.

1. Download `BatSign-iPhone-…-free.ipa` to a computer.
2. Install [Sideloadly](https://sideloadly.io) on Windows or macOS. On Windows it also needs iTunes and iCloud from Apple's website, not the Microsoft Store.
3. Connect the iPhone with a cable, drop the IPA into Sideloadly, enter your Apple ID and click **Start**.
4. On the iPhone, open **Settings → General → VPN & Device Management**, select your Apple ID and tap **Trust**.
5. Turn on **Settings → Privacy & Security → Developer Mode** and restart the phone.
6. Repeat the install **every 7 days** to keep the app working. Your data stays. AltStore or SideStore can refresh it automatically.

The free build has no widget, SMS-code AutoFill, Siri or wake-up over the internet. Calls, texts, contacts and call audio over Bluetooth all work.

## Pair the phones

1. On the Sender, open **Connection → Show QR code** and allow Nearby devices if Android asks.
2. On the second phone, scan the QR code and allow notifications.
3. On the Sender, choose what to share (calls, SMS, contacts) under **Sharing**.
4. Turn on **Call control** to answer and place calls. To hear calls on the second phone, follow the one-time [call audio setup](android/README.md#call-audio) with Wireless debugging.
5. On iPhone, tap the gear at the top of **Recents**, then **Test Connection**.

A Sender remembers up to eight paired phones.

## Limitations

- If you force-quit the app on iPhone, iOS stops background delivery until you open it again.
- The phones must be within Bluetooth range. Waking the iPhone remotely needs a paid Apple account and your own push server ([`services/push`](services/push)).
- Relaying call audio depends on the Android phone's hardware and does not work on every model.
- This release has not been tested on every phone yet. Please [report problems](https://github.com/mmhdih/BatSign/issues).

## Privacy and security

- Pairing uses a QR code with P-256 keys, and all traffic is encrypted with AES-256-GCM.
- Call audio, texts and contacts stay between your phones. A connection report is sent only when you choose to send one.
- Details: [security design](docs/security.md) · [Bluetooth protocol](docs/protocol-v1.md)

## TestFlight (paid Apple Developer account)

With a paid account you can install the full iPhone app, including the widget, SMS-code AutoFill and Siri, through TestFlight. Add the secrets listed at the top of [`testflight.yml`](.github/workflows/testflight.yml) to the repository settings and run **Bat Sign to TestFlight** from the Actions tab.

## Build from source

| Part | Tools | Command or guide |
|---|---|---|
| Android | JDK 21, Android SDK 36 | In `android`: `./gradlew :app:assembleDebug :receiver:assembleDebug` · [guide](android/README.md) |
| iPhone | Xcode 26 | `ios/ezcall.xcodeproj` · [guide](ios/README.md) |
| Push server | Node.js | [`services/push`](services/push) |

To publish a release, set the same new version in `android/app`, `android/receiver` and the iOS project and merge it into `main`. [`release.yml`](.github/workflows/release.yml) then creates the `v<version>` tag, builds everything, signs the APKs with the `BATSIGN_ANDROID_SIGNING_PASSPHRASE` secret and publishes the release. Never change that secret: Android refuses updates signed with a different key.

## Credits and license

Bat Sign is built on [EZcall](https://github.com/ehsatn/EZcall), and its Bluetooth protocol is unchanged. The code is under the [MIT License](LICENSE); third-party components keep their own terms ([notices](THIRD_PARTY.md)). The Bat Sign logo is an original design and is not affiliated with any other brand or character.
