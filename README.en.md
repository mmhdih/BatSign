<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/SVG/bat-sign-reverse.svg">
    <img src="docs/brand/SVG/bat-sign-primary.svg" width="360" alt="Bat Sign">
  </picture>
</p>

<h3 align="center">Call from this phone with the SIM in your other phone.</h3>

<p align="center">A simple fork of <a href="https://github.com/ehsatn/EZcall"><b>EZcall</b></a> · All rights to EZcall remain with its original creator · Fork maintained by <a href="https://github.com/mmhdih">@mmhdih</a></p>

<p align="center">
  <a href="https://github.com/mmhdih/BatSign/releases/latest"><b>Download the latest release</b></a> ·
  <a href="README.md">فارسی</a> ·
  <a href="https://github.com/mmhdih/BatSign/issues">Report a problem</a>
</p>

## What is Bat Sign?

One call, two roles: the SIM stays in an Android phone, and you dial, answer and text from your other phone, iPhone or Android.

- **The phone with the SIM:** the Android phone that holds the SIM. It runs **Bat Sign Sender**.
- **This phone:** the phone in your hand. An iPhone with **Bat Sign**, or an Android phone with **Bat Sign Receiver**.

The two phones connect over Bluetooth Low Energy. Pairing and everyday use need no internet connection and no account.

<p align="center">
  <img src="docs/screenshots/ios-en-02-recents.webp" width="200" alt="Recents on iPhone">
  <img src="docs/screenshots/ios-en-14-in-call.webp" width="200" alt="In-call screen on iPhone">
  <img src="docs/screenshots/android-receiver-en-01-calls.webp" width="200" alt="Calls in the Android Receiver">
  <img src="docs/screenshots/android-sender-en-01-home.webp" width="200" alt="Sender home">
</p>

## Features

- **Calls:** dial with the other phone's SIM and answer or decline calls. On supported phones, call audio plays on this phone too.
- **SMS:** read and send texts. Up to 5,000 earlier messages are synced.
- **Contacts:** a copy of the SIM phone's contacts is kept on this phone (up to 5,000).
- **An iPhone app like Phone:** Favorites, Recents, Contacts, Keypad and Messages tabs, the native incoming-call screen (CallKit) and a Phone-style in-call screen.
- **iPhone personalization:** light or dark appearance, accent color, ringtone, app icon (Default, Light, Mint, Mono), keypad sounds and haptics, and contact posters.
- **Material Design on Android:** both Android apps follow Material 3.
- **English and Persian**, following the phone's language.

## Download

Every file is on the [latest release page](https://github.com/mmhdih/BatSign/releases/latest):

| Phone | File | Requires |
|---|---|---|
| The phone with the SIM (Android) | `batsign-sender-…-release.apk` | Android 8+ with Bluetooth. Call audio needs Android 13+. |
| This phone: Android | `batsign-receiver-…-release.apk` | Android 10+ |
| This phone: iPhone | `BatSign-iPhone-…-free.ipa` | iOS 17+ |

## Install on Android

1. Download and open the APK on the phone that will use it. Allow installs from that source if Android asks.
2. From version 1.1.1, Bat Sign has its own package name and installs separately from EZcall. If EZcall is installed too, keep only one of them running: both use the same Bluetooth service.
   - If you installed Bat Sign 1.1.0 or earlier, uninstall it once, install the new version and pair the two phones again.
3. Later versions are offered and installed from inside the app.

## Install on iPhone

There are three ways. For a free install on your own phone we recommend **SideStore**.

| Method | Cost | Computer | Renewal |
|---|---|---|---|
| [SideStore](#install-with-sidestore-recommended) | Free | Once | Every 7 days, on the phone |
| [Sideloadly](#install-with-sideloadly) | Free | Every time | Every 7 days, with a computer |
| [TestFlight](#testflight-paid-apple-developer-account) | Apple Developer account | Not needed | Every 90 days, automatic |

The free iPhone build has no widget, SMS-code AutoFill, Siri or wake-up over the internet. Calls, texts, contacts and call audio over Bluetooth all work.

### Install with SideStore (recommended)

**Once, on a computer:**
1. Get the official installer (**iloader**) for Windows, macOS or Linux from [sidestore.io](https://sidestore.io). On Windows, also install iTunes and iCloud from Apple's website, not the Microsoft Store.
2. Connect the iPhone with a cable and tap **Trust** on the phone.
3. Open iloader, sign in with your Apple ID and install SideStore. It also places a pairing file on the phone so later renewals need no computer.

**On the iPhone:**
1. **Settings → General → VPN & Device Management** → select your Apple ID → **Trust**.
2. Turn on **Settings → Privacy & Security → Developer Mode**, then confirm **Turn On** after the restart.
3. Install **LocalDevVPN** from the App Store and tap **Connect**. This VPN stays on the phone; it lets SideStore sign apps.
4. Open SideStore and sign in with the same Apple ID.
5. In Safari, download `BatSign-iPhone-…-free.ipa` from the [latest release page](https://github.com/mmhdih/BatSign/releases/latest).
6. In SideStore, open **My Apps** → **+** → choose the IPA from Files.

**Every 7 days:** turn on LocalDevVPN and tap **Refresh All** in SideStore. If you miss it, the app won't open until the next refresh, but its data stays.

> An iPhone keeps only one VPN on at a time. While installing or refreshing, turn other VPNs off and LocalDevVPN on.
>
> A free Apple ID holds at most 3 apps at a time, SideStore included.

### Install with Sideloadly

1. Install [Sideloadly](https://sideloadly.io) on Windows or macOS.
2. Connect the iPhone with a cable, drop the IPA into Sideloadly, enter your Apple ID and click **Start**.
3. On the iPhone, **Trust** your Apple ID under **VPN & Device Management** and turn on **Developer Mode**.
4. Repeat every 7 days. Your data stays.

### TestFlight (paid Apple Developer account)

With a paid account you install the full iPhone app, including the widget, SMS-code AutoFill and Siri, from TestFlight without a computer. Add the secrets listed at the top of [`testflight.yml`](.github/workflows/testflight.yml) to the repository settings and run **Bat Sign to TestFlight** from the Actions tab.

## Step-by-step pairing

### Step 1: Prepare the phone with the SIM

Open Bat Sign Sender and tap **Start setup guide**. Allow Nearby devices, calls, SMS and contacts if Android asks.

<p align="center">
  <img src="docs/screenshots/android-sender-en-08-welcome.webp" width="200" alt="Sender welcome">
  <img src="docs/screenshots/android-sender-en-09-guide.webp" width="200" alt="Pairing guide">
</p>

### Step 2: Show the QR code

On the **Connection** tab, tap **Show QR code**. The code is valid for about 2 minutes.

<p align="center">
  <img src="docs/screenshots/android-sender-en-02-connection.webp" width="200" alt="Connect a second phone">
  <img src="docs/screenshots/android-sender-en-03-pairing-qr.webp" width="200" alt="Pairing QR code">
</p>

### Step 3: Scan it on this phone

**iPhone:** open Bat Sign, tap **Scan QR Code**, scan the code and allow call and text notifications.

<p align="center">
  <img src="docs/screenshots/ios-en-20-welcome.webp" width="200" alt="Link your Android on iPhone">
  <img src="docs/screenshots/ios-en-22-notifications.webp" width="200" alt="Notification permission on iPhone">
</p>

**Android:** open Bat Sign Receiver, tap **Scan QR code** and scan the code. If you have the code as a picture, tap **Choose QR image**.

<p align="center">
  <img src="docs/screenshots/android-receiver-en-20-welcome.webp" width="200" alt="Pairing in the Android Receiver">
</p>

### Step 4: Choose what to share

On the phone with the SIM, open the **Sharing** tab and choose what reaches this phone: call alerts, caller number, call history, **Call control** (to answer and dial), SMS, sending SMS and contacts.

<p align="center">
  <img src="docs/screenshots/android-sender-en-04-sharing.webp" width="200" alt="Choose what to share">
</p>

### Step 5 (optional): Call audio

To hear calls on this phone, open **Audio → Set up call audio** on the phone with the SIM. The recommended method is Wireless debugging, needed only once ([full guide](android/README.md#call-audio)).

<p align="center">
  <img src="docs/screenshots/android-sender-en-06-call-audio.webp" width="200" alt="Call audio status">
  <img src="docs/screenshots/android-sender-en-07-audio-setup.webp" width="200" alt="Ways to set up call audio">
</p>

### Step 6: Test the connection

- **iPhone:** gear at the top → **Android** → **Test Connection**. The status should read "Connected".
- **Android:** Settings → **Test connection**.
- The phone with the SIM also lists the other phone as "Connected".

<p align="center">
  <img src="docs/screenshots/ios-en-13-connection-status.webp" width="200" alt="Connection status on iPhone">
  <img src="docs/screenshots/android-sender-en-01-home.webp" width="200" alt="The other phone is connected">
</p>

Done. Now call from this phone with the SIM in your other phone.

### If the connection drops

"Lost connection to your other phone" means the phones are not connected. Check Bluetooth on both, bring them closer and tap **Reconnect**. A Sender remembers up to eight phones.

<p align="center">
  <img src="docs/screenshots/android-receiver-en-09-connection.webp" width="200" alt="Lost connection and reconnect">
</p>

## Screenshots

### iPhone

| Favorites | Recents | Contacts | Keypad |
|:-:|:-:|:-:|:-:|
| <img src="docs/screenshots/ios-en-01-favorites.webp" width="180"> | <img src="docs/screenshots/ios-en-02-recents.webp" width="180"> | <img src="docs/screenshots/ios-en-03-contacts.webp" width="180"> | <img src="docs/screenshots/ios-en-05-keypad.webp" width="180"> |
| **Messages** | **Conversation** | **New message** | **In call** |
| <img src="docs/screenshots/ios-en-06-messages.webp" width="180"> | <img src="docs/screenshots/ios-en-07-conversation.webp" width="180"> | <img src="docs/screenshots/ios-en-08-new-message.webp" width="180"> | <img src="docs/screenshots/ios-en-14-in-call.webp" width="180"> |
| **Settings** | **Personalization** | **Ringtone** | **Connection** |
| <img src="docs/screenshots/ios-en-09-settings.webp" width="180"> | <img src="docs/screenshots/ios-en-10-personalization.webp" width="180"> | <img src="docs/screenshots/ios-en-12-ringtone.webp" width="180"> | <img src="docs/screenshots/ios-en-13-connection-status.webp" width="180"> |

### Bat Sign Receiver (Android)

| Calls | Keypad | Messages | Conversation |
|:-:|:-:|:-:|:-:|
| <img src="docs/screenshots/android-receiver-en-01-calls.webp" width="180"> | <img src="docs/screenshots/android-receiver-en-02-keypad.webp" width="180"> | <img src="docs/screenshots/android-receiver-en-03-messages.webp" width="180"> | <img src="docs/screenshots/android-receiver-en-04-conversation.webp" width="180"> |
| **Contacts** | **Contact details** | **Settings** | **Pairing** |
| <img src="docs/screenshots/android-receiver-en-06-contacts.webp" width="180"> | <img src="docs/screenshots/android-receiver-en-07-contact-detail.webp" width="180"> | <img src="docs/screenshots/android-receiver-en-08-settings.webp" width="180"> | <img src="docs/screenshots/android-receiver-en-20-welcome.webp" width="180"> |

### Bat Sign Sender (the phone with the SIM)

| Connection | Sharing | Call audio | Settings |
|:-:|:-:|:-:|:-:|
| <img src="docs/screenshots/android-sender-en-01-home.webp" width="180"> | <img src="docs/screenshots/android-sender-en-04-sharing.webp" width="180"> | <img src="docs/screenshots/android-sender-en-06-call-audio.webp" width="180"> | <img src="docs/screenshots/android-sender-en-05-settings.webp" width="180"> |

The screenshots use made-up data. Names and numbers are not real.

## Limitations

- The phones must be within Bluetooth range. Waking the iPhone remotely needs a paid Apple account and your own push server ([`services/push`](services/push)).
- If you force-quit Bat Sign on iPhone, iOS stops background delivery until you open it again.
- Relaying call audio depends on the Android phone's hardware and does not work on every model.
- This release has not been tested on every phone yet. Please [report problems](https://github.com/mmhdih/BatSign/issues).

## Privacy

- Pairing uses a QR code with P-256 keys, and traffic between the phones is encrypted with AES-256-GCM.
- Call audio, texts and contacts stay between your phones. A connection report is sent only when you choose to send one.
- Details: [security design](docs/security.md) · [Bluetooth protocol](docs/protocol-v1.md)

## For developers

| Part | Tools | Command or guide |
|---|---|---|
| Android | JDK 21, Android SDK 36 | In `android`: `./gradlew :app:assembleDebug :receiver:assembleDebug` · [guide](android/README.md) |
| iPhone | Xcode 26 | `ios/ezcall.xcodeproj` · [guide](ios/README.md) |
| Push server | Node.js | [`services/push`](services/push) |
| README screenshots | GitHub Actions | [`screenshots.yml`](.github/workflows/screenshots.yml) |
| Brand identity | — | [Brand guide and logo files](docs/brand) |

**Publishing a release:** set the same new version in `android/app`, `android/receiver` and the iOS project and merge it into `main`. [`release.yml`](.github/workflows/release.yml) then creates the `v<version>` tag, builds everything, signs the APKs with the `BATSIGN_ANDROID_SIGNING_PASSPHRASE` secret and publishes the release. Never change that secret: Android refuses updates signed with a different key.

## About, rights and support

**Bat Sign is a simple fork of [EZcall](https://github.com/ehsatn/EZcall)**, and all rights to EZcall remain with its original creator. The core of the app, including the Bluetooth protocol and most features, is EZcall's work. EZcall's commit history is kept in this repository.

The fork is maintained by [@mmhdih](https://github.com/mmhdih), who added these changes:

- **Security:**
  - Other apps on the phone with the SIM can no longer fake text messages.
  - A paired phone without USSD permission can no longer run codes such as call forwarding.
  - Nearby Bluetooth devices can no longer block pairing.
  - The phone's Bluetooth name is advertised only while pairing.
- **Android stability:**
  - Fixed background-service crashes.
  - Reconnection is faster.
  - Scheduled texts are sent on time.
  - Accessibility is better.
- **iPhone:**
  - No more ghost calls from invalid pushes.
  - Declining from the Lock Screen always works.
  - A forgotten phone no longer wakes the iPhone.
  - AutoFill codes are no longer lost while the phone is locked.
  - The app builds with Xcode 26.
- **Push server code:** one attacker can no longer lock the service for everyone.
- **Look:** an iPhone interface in the style of the Phone app, with personalization, and the Bat Sign brand.

The full technical list was also sent to EZcall's creator. The apps show the same information under **Settings → About Bat Sign**.

**Donations:** the wallets on the "Support EZcall's creator" page in the Android apps belong to EZcall's original creator, and donations go directly to them. Report problems with Bat Sign itself through [Issues](https://github.com/mmhdih/BatSign/issues).

**License:** the code is under the [MIT License](LICENSE); third-party components keep their own terms ([notices](THIRD_PARTY.md)).
