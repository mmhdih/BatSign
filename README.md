<div dir="rtl" align="right">

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/SVG/bat-sign-reverse.svg">
    <img src="docs/brand/SVG/bat-sign-primary.svg" width="360" alt="Bat Sign">
  </picture>
</p>

<h3 align="center">از همین گوشی، با سیم‌کارت گوشی دیگرت تماس بگیر.</h3>

<p align="center">یک فورک ساده از <a href="https://github.com/ehsatn/EZcall"><b>EZcall</b></a> · تمامی حقوق EZcall برای سازندهٔ اصلی آن محفوظ است · نگهداری فورک: <a href="https://github.com/mmhdih">@mmhdih</a></p>

<p align="center">
  <a href="https://github.com/mmhdih/BatSign/releases/latest"><b>دانلود آخرین نسخه</b></a> ·
  <a href="README.en.md">English</a> ·
  <a href="https://github.com/mmhdih/BatSign/issues">گزارش مشکل</a>
</p>

## Bat Sign چیست؟

یک تماس، دو نقش: سیم‌کارت در یک گوشی اندرویدی می‌ماند و شما با گوشی دیگرتان، آیفون یا اندروید، شماره می‌گیرید، تماس را جواب می‌دهید و پیامک می‌فرستید.

- **گوشیِ سیم‌کارت‌دار:** گوشی اندرویدی که سیم‌کارت در آن است. برنامهٔ **Bat Sign فرستنده** روی آن نصب می‌شود.
- **این گوشی:** گوشی‌ای که در دست شماست. آیفون با برنامهٔ **Bat Sign**، یا گوشی اندرویدی با برنامهٔ **Bat Sign گیرنده**.

دو گوشی با بلوتوث کم‌مصرف (BLE) به هم وصل می‌شوند. برای جفت‌کردن و استفادهٔ روزمره نه اینترنت لازم است و نه حساب کاربری.

<p align="center">
  <img src="docs/screenshots/ios-fa-02-recents.webp" width="200" alt="تماس‌های اخیر در آیفون">
  <img src="docs/screenshots/ios-fa-14-in-call.webp" width="200" alt="صفحهٔ تماس در آیفون">
  <img src="docs/screenshots/android-receiver-fa-01-calls.webp" width="200" alt="تماس‌ها در گیرندهٔ اندروید">
  <img src="docs/screenshots/android-sender-fa-01-home.webp" width="200" alt="صفحهٔ اصلی فرستنده">
</p>

## قابلیت‌ها

- **تماس:** با سیم‌کارت گوشی دیگر شماره بگیرید و تماس‌ها را جواب دهید یا رد کنید. در گوشی‌هایی که پشتیبانی می‌کنند، صدای تماس هم به «این گوشی» می‌آید.
- **پیامک:** پیامک‌ها را بخوانید و بفرستید. تا ۵٬۰۰۰ پیامک قبلی همگام می‌شود.
- **مخاطبین:** یک نسخه از مخاطبین گوشی سیم‌کارت‌دار روی «این گوشی» ذخیره می‌شود (تا ۵٬۰۰۰ مخاطب).
- **آیفون شبیه برنامهٔ Phone:** زبانه‌های علاقه‌مندی‌ها، اخیر، مخاطبین، صفحه‌کلید و پیام‌ها، صفحهٔ تماس ورودی خود آیفون (CallKit) و صفحهٔ «در حال تماس» به سبک آیفون.
- **شخصی‌سازی در آیفون:** حالت روشن یا تیره، رنگ تأکیدی، زنگ تماس، نماد برنامه (پیش‌فرض، روشن، نعنایی، تک‌رنگ)، صدا و لرزش صفحه‌کلید، و پوستر مخاطب.
- **اندروید با Material Design:** هر دو برنامهٔ اندروید طبق اصول Material 3 و با فونت وزیر برای فارسی.
- **فارسی و انگلیسی**، هماهنگ با زبان گوشی.

## دانلود

همهٔ فایل‌ها در [صفحهٔ آخرین نسخه](https://github.com/mmhdih/BatSign/releases/latest) هستند:

| گوشی | فایل | نیازمندی |
|---|---|---|
| گوشیِ سیم‌کارت‌دار (اندروید) | `batsign-sender-…-release.apk` | اندروید ۸ یا بالاتر با بلوتوث. صدای تماس به اندروید ۱۳ یا بالاتر نیاز دارد. |
| این گوشی: اندروید | `batsign-receiver-…-release.apk` | اندروید ۱۰ یا بالاتر |
| این گوشی: آیفون | `BatSign-iPhone-…-free.ipa` | iOS 17 یا بالاتر |

## نصب روی اندروید

1. فایل APK را روی همان گوشی دانلود و باز کنید. اگر اندروید پرسید، اجازهٔ «نصب از این منبع» را بدهید.
2. Bat Sign از نسخهٔ 1.1.1 شناسهٔ بستهٔ خودش را دارد و جدا از EZcall نصب می‌شود. اگر EZcall هم نصب است، فقط یکی را روشن نگه دارید، چون هر دو از یک سرویس بلوتوث استفاده می‌کنند.
   - اگر Bat Sign 1.1.0 یا قدیمی‌تر را نصب کرده بودید، یک بار حذفش کنید، نسخهٔ جدید را نصب کنید و دو گوشی را دوباره جفت کنید.
3. نسخه‌های بعدی از داخل خود برنامه پیشنهاد و نصب می‌شوند.

## نصب روی آیفون

سه راه هست. برای نصب رایگان روی گوشی خودتان **SideStore** را پیشنهاد می‌کنیم.

| روش | هزینه | کامپیوتر | تمدید |
|---|---|---|---|
| [SideStore](#نصب-با-sidestore-پیشنهادی) | رایگان | فقط یک بار | هر ۷ روز، روی خود گوشی |
| [Sideloadly](#نصب-با-sideloadly) | رایگان | هر بار | هر ۷ روز، با کامپیوتر |
| [TestFlight](#testflight-حساب-پولی-apple-developer) | حساب Apple Developer | لازم نیست | هر ۹۰ روز، خودکار |

نسخهٔ رایگان آیفون ویجت، پرکردن خودکار کد پیامکی، سیری و بیدارشدن از راه اینترنت را ندارد. تماس، پیامک، مخاطبین و صدای تماس از طریق بلوتوث کار می‌کنند.

### نصب با SideStore (پیشنهادی)

**یک بار روی کامپیوتر:**
1. به سایت [sidestore.io](https://sidestore.io) بروید و نصب‌کنندهٔ رسمی (**iloader**) را برای ویندوز، مک یا لینوکس بگیرید. در ویندوز، iTunes و iCloud نسخهٔ سایت اپل (نه Microsoft Store) را هم نصب کنید.
2. آیفون را با کابل وصل کنید و روی گوشی **Trust** را بزنید.
3. iloader را باز کنید، با Apple ID وارد شوید و SideStore را نصب کنید. این برنامه «فایل جفت‌سازی» را هم روی گوشی می‌گذارد تا تمدیدهای بعدی بدون کامپیوتر انجام شود.

**روی آیفون:**
1. **Settings ← General ← VPN & Device Management** ← Apple ID خود را انتخاب و **Trust** کنید.
2. **Settings ← Privacy & Security ← Developer Mode** را روشن کنید و بعد از ری‌استارت، **Turn On** را تأیید کنید.
3. برنامهٔ **LocalDevVPN** را از App Store نصب کنید و **Connect** را بزنید. این VPN فقط داخل گوشی کار می‌کند تا SideStore بتواند برنامه را امضا کند.
4. SideStore را باز کنید و با همان Apple ID وارد شوید.
5. در Safari فایل `BatSign-iPhone-…-free.ipa` را از [صفحهٔ آخرین نسخه](https://github.com/mmhdih/BatSign/releases/latest) دانلود کنید.
6. در SideStore، زبانهٔ **My Apps** ← دکمهٔ **+** ← فایل IPA را از Files انتخاب کنید.

**تمدید هر ۷ روز:** LocalDevVPN را روشن کنید و در SideStore **Refresh All** را بزنید. اگر تمدید فراموش شود، برنامه تا Refresh بعدی باز نمی‌شود، ولی اطلاعاتش پاک نمی‌شود.

> آیفون هم‌زمان فقط یک VPN را روشن نگه می‌دارد. هنگام نصب یا Refresh، فیلترشکن دیگر را خاموش و LocalDevVPN را روشن کنید.
>
> Apple ID رایگان حداکثر ۳ برنامه را هم‌زمان نگه می‌دارد. خود SideStore یکی از آن‌هاست.

### نصب با Sideloadly

1. [Sideloadly](https://sideloadly.io) را روی ویندوز یا مک نصب کنید.
2. آیفون را با کابل وصل کنید، فایل IPA را داخل Sideloadly بکشید، Apple ID را وارد کنید و **Start** را بزنید.
3. روی آیفون Apple ID را در **VPN & Device Management** تأیید (**Trust**) کنید و **Developer Mode** را روشن کنید.
4. هر ۷ روز همین کار را تکرار کنید. اطلاعات برنامه می‌ماند.

### TestFlight (حساب پولی Apple Developer)

با حساب پولی، نسخهٔ کامل آیفون همراه با ویجت، پرکردن خودکار کد و سیری را از TestFlight نصب می‌کنید و کامپیوتر لازم نیست. Secretها را طبق راهنمای بالای [`testflight.yml`](.github/workflows/testflight.yml) در تنظیمات مخزن بگذارید و از تب Actions گزینهٔ **Bat Sign to TestFlight** را اجرا کنید.

## راهنمای قدم‌به‌قدم اتصال

### قدم ۱: آماده‌کردن گوشیِ سیم‌کارت‌دار

Bat Sign فرستنده را باز کنید و **شروع راهنمای راه‌اندازی** را بزنید. اگر اندروید دسترسی Nearby devices، تماس، پیامک و مخاطبین را خواست، اجازه بدهید.

<p align="center">
  <img src="docs/screenshots/android-sender-fa-08-welcome.webp" width="200" alt="خوش‌آمد فرستنده">
  <img src="docs/screenshots/android-sender-fa-09-guide.webp" width="200" alt="راهنمای جفت‌سازی">
</p>

### قدم ۲: نمایش کد QR

در زبانهٔ **اتصال** دکمهٔ **نمایش کد QR** را بزنید. کد تا حدود ۲ دقیقه معتبر است.

<p align="center">
  <img src="docs/screenshots/android-sender-fa-02-connection.webp" width="200" alt="اتصال گوشی دوم">
  <img src="docs/screenshots/android-sender-fa-03-pairing-qr.webp" width="200" alt="کد QR جفت‌سازی">
</p>

### قدم ۳: اسکن کد روی این گوشی

**آیفون:** Bat Sign را باز کنید و **اسکن کد QR** را بزنید، کد را اسکن کنید و اجازهٔ اعلان تماس و پیامک را بدهید.

<p align="center">
  <img src="docs/screenshots/ios-fa-20-welcome.webp" width="200" alt="اتصال به گوشی اندروید در آیفون">
  <img src="docs/screenshots/ios-fa-22-notifications.webp" width="200" alt="اجازهٔ اعلان در آیفون">
</p>

**اندروید:** Bat Sign گیرنده را باز کنید، **اسکن کد QR** را بزنید و کد را اسکن کنید. اگر کد را به‌صورت عکس دارید، **انتخاب تصویر کد QR** را بزنید.

<p align="center">
  <img src="docs/screenshots/android-receiver-fa-20-welcome.webp" width="200" alt="جفت‌سازی در گیرندهٔ اندروید">
</p>

### قدم ۴: انتخاب موارد اشتراک‌گذاری

روی گوشیِ سیم‌کارت‌دار، زبانهٔ **اشتراک‌گذاری** را باز کنید و انتخاب کنید چه چیزهایی به این گوشی برسد: هشدار تماس، شمارهٔ تماس‌گیرنده، تاریخچهٔ تماس، **کنترل تماس** (برای جواب‌دادن و شماره‌گرفتن)، پیامک، ارسال پیامک و مخاطبین.

<p align="center">
  <img src="docs/screenshots/android-sender-fa-04-sharing.webp" width="200" alt="انتخاب موارد اشتراک‌گذاری">
</p>

### قدم ۵ (اختیاری): صدای تماس

برای این‌که صدای تماس روی این گوشی پخش شود، روی گوشیِ سیم‌کارت‌دار زبانهٔ **صدا** ← **راه‌اندازی صدای تماس** را بزنید. روش پیشنهادی Wireless debugging است و فقط یک بار لازم است ([راهنمای کامل](android/README.md#call-audio)).

<p align="center">
  <img src="docs/screenshots/android-sender-fa-06-call-audio.webp" width="200" alt="وضعیت صدای تماس">
  <img src="docs/screenshots/android-sender-fa-07-audio-setup.webp" width="200" alt="روش‌های راه‌اندازی صدای تماس">
</p>

### قدم ۶: آزمایش اتصال

- **آیفون:** چرخ‌دندهٔ بالای صفحه ← **Android** ← **آزمایش اتصال**. وضعیت باید «متصل» باشد.
- **اندروید:** تنظیمات ← **آزمایش اتصال**.
- روی گوشیِ سیم‌کارت‌دار هم گوشی دوم با برچسب «متصل» دیده می‌شود.

<p align="center">
  <img src="docs/screenshots/ios-fa-13-connection-status.webp" width="200" alt="وضعیت اتصال در آیفون">
  <img src="docs/screenshots/android-sender-fa-01-home.webp" width="200" alt="گوشی دوم متصل است">
</p>

تمام شد. حالا از همین گوشی، با سیم‌کارت گوشی دیگرتان تماس بگیرید.

### اگر ارتباط قطع شد

پیام «ارتباط با گوشی دوم قطع شد» یعنی دو گوشی به هم وصل نیستند. بلوتوث هر دو گوشی را بررسی کنید، آن‌ها را به هم نزدیک کنید و **اتصال دوباره** را بزنید. یک فرستنده تا هشت گوشی را به خاطر می‌سپارد.

<p align="center">
  <img src="docs/screenshots/android-receiver-fa-09-connection.webp" width="200" alt="قطع ارتباط و اتصال دوباره">
</p>

## تصاویر برنامه

### آیفون

| علاقه‌مندی‌ها | اخیر | مخاطبین | کارت مخاطب |
|:-:|:-:|:-:|:-:|
| <img src="docs/screenshots/ios-fa-01-favorites.webp" width="180"> | <img src="docs/screenshots/ios-fa-02-recents.webp" width="180"> | <img src="docs/screenshots/ios-fa-03-contacts.webp" width="180"> | <img src="docs/screenshots/ios-fa-04-contact-detail.webp" width="180"> |
| **صفحه‌کلید** | **پیام‌ها** | **گفتگو** | **پیامک جدید** |
| <img src="docs/screenshots/ios-fa-05-keypad.webp" width="180"> | <img src="docs/screenshots/ios-fa-06-messages.webp" width="180"> | <img src="docs/screenshots/ios-fa-07-conversation.webp" width="180"> | <img src="docs/screenshots/ios-fa-08-new-message.webp" width="180"> |
| **در حال تماس** | **تنظیمات** | **شخصی‌سازی** | **زنگ تماس** |
| <img src="docs/screenshots/ios-fa-14-in-call.webp" width="180"> | <img src="docs/screenshots/ios-fa-09-settings.webp" width="180"> | <img src="docs/screenshots/ios-fa-10-personalization.webp" width="180"> | <img src="docs/screenshots/ios-fa-12-ringtone.webp" width="180"> |

### Bat Sign گیرنده (اندروید)

| تماس‌ها | صفحه‌کلید | پیامک‌ها | گفتگو |
|:-:|:-:|:-:|:-:|
| <img src="docs/screenshots/android-receiver-fa-01-calls.webp" width="180"> | <img src="docs/screenshots/android-receiver-fa-02-keypad.webp" width="180"> | <img src="docs/screenshots/android-receiver-fa-03-messages.webp" width="180"> | <img src="docs/screenshots/android-receiver-fa-04-conversation.webp" width="180"> |
| **مخاطبان** | **جزئیات مخاطب** | **تنظیمات** | **جفت‌سازی** |
| <img src="docs/screenshots/android-receiver-fa-06-contacts.webp" width="180"> | <img src="docs/screenshots/android-receiver-fa-07-contact-detail.webp" width="180"> | <img src="docs/screenshots/android-receiver-fa-08-settings.webp" width="180"> | <img src="docs/screenshots/android-receiver-fa-20-welcome.webp" width="180"> |

### Bat Sign فرستنده (گوشیِ سیم‌کارت‌دار)

| اتصال | اشتراک‌گذاری | صدای تماس | تنظیمات |
|:-:|:-:|:-:|:-:|
| <img src="docs/screenshots/android-sender-fa-01-home.webp" width="180"> | <img src="docs/screenshots/android-sender-fa-04-sharing.webp" width="180"> | <img src="docs/screenshots/android-sender-fa-06-call-audio.webp" width="180"> | <img src="docs/screenshots/android-sender-fa-05-settings.webp" width="180"> |

تصاویر با اطلاعات ساختگی گرفته شده‌اند. نام‌ها و شماره‌ها واقعی نیستند.

## محدودیت‌ها

- دو گوشی باید در برد بلوتوث هم باشند. بیدارکردن آیفون از راه دور به حساب پولی اپل و سرور Push خودتان ([`services/push`](services/push)) نیاز دارد.
- اگر Bat Sign را در آیفون با کشیدن به بالا کامل ببندید، iOS تا باز کردن دوباره اجازهٔ دریافت در پس‌زمینه را نمی‌دهد.
- رساندن صدای تماس به گوشی دوم به سخت‌افزار گوشی اندرویدی بستگی دارد و روی همهٔ مدل‌ها کار نمی‌کند.
- این نسخه هنوز روی همهٔ گوشی‌ها آزمایش نشده است. اگر مشکلی دیدید، [گزارش دهید](https://github.com/mmhdih/BatSign/issues).

## حریم خصوصی

- جفت‌سازی با کد QR و کلید P-256 انجام می‌شود و داده‌های بین دو گوشی با AES-256-GCM رمز می‌شوند.
- صدا، پیامک و مخاطبین فقط بین گوشی‌های شما جابه‌جا می‌شوند. «گزارش اتصال» فقط وقتی ارسال می‌شود که خودتان آن را بفرستید.
- جزئیات: [طراحی امنیتی](docs/security.md) · [پروتکل بلوتوث](docs/protocol-v1.md)

## برای توسعه‌دهنده‌ها

| بخش | ابزار | دستور یا راهنما |
|---|---|---|
| اندروید | JDK 21 و Android SDK 36 | در پوشهٔ `android`: `./gradlew :app:assembleDebug :receiver:assembleDebug` · [راهنما](android/README.md) |
| آیفون | Xcode 26 | `ios/ezcall.xcodeproj` · [راهنما](ios/README.md) |
| سرور Push | Node.js | [`services/push`](services/push) |
| تصاویر README | GitHub Actions | [`screenshots.yml`](.github/workflows/screenshots.yml) |
| هویت برند | — | [راهنمای برند و فایل‌های لوگو](docs/brand) |

**انتشار نسخه:** شمارهٔ نسخهٔ جدید را در `android/app`، `android/receiver` و پروژهٔ iOS یکسان کنید و در `main` ادغام کنید. [`release.yml`](.github/workflows/release.yml) تگ `v<نسخه>` را می‌سازد، فایل‌ها را می‌سازد، APKها را با Secret `BATSIGN_ANDROID_SIGNING_PASSPHRASE` امضا می‌کند و نسخه را منتشر می‌کند. این Secret را هرگز عوض نکنید، وگرنه به‌روزرسانی روی نسخهٔ نصب‌شده انجام نمی‌شود.

## درباره، حقوق و حمایت

**Bat Sign یک فورک ساده از [EZcall](https://github.com/ehsatn/EZcall) است** و تمامی حقوق EZcall برای سازندهٔ اصلی آن محفوظ است. هستهٔ برنامه، از جمله پروتکل بلوتوث و بیشتر امکانات، کار EZcall است. تاریخچهٔ کامیت‌های EZcall هم در همین مخزن حفظ شده است.

این فورک را [@mmhdih](https://github.com/mmhdih) نگهداری می‌کند و این تغییرها را به آن اضافه کرده است:

- **امنیت:**
  - برنامه‌های دیگرِ گوشیِ سیم‌کارت‌دار دیگر نمی‌توانند پیامک جعلی بسازند.
  - گوشیِ جفت‌شده بدون اجازهٔ USSD دیگر نمی‌تواند کدهایی مثل دایورت تماس را اجرا کند.
  - دستگاه‌های بلوتوثیِ اطراف دیگر نمی‌توانند جلوی جفت‌شدن را بگیرند.
  - نام بلوتوث گوشی فقط هنگام جفت‌کردن پخش می‌شود.
- **پایداری اندروید:**
  - کرش‌های سرویس پس‌زمینه رفع شد.
  - اتصال دوباره سریع‌تر است.
  - پیامک زمان‌بندی‌شده به‌موقع ارسال می‌شود.
  - دسترس‌پذیری بهتر شد.
- **آیفون:**
  - تماس شبح با Push نامعتبر دیگر نمی‌آید.
  - ردکردن تماس از صفحهٔ قفل همیشه کار می‌کند.
  - گوشیِ فراموش‌شده دیگر آیفون را بیدار نمی‌کند.
  - کدهای AutoFill در حالت قفل از دست نمی‌روند.
  - برنامه با Xcode 26 ساخته می‌شود.
- **کد سرور Push:** یک مهاجم دیگر نمی‌تواند سرویس را برای همه قفل کند.
- **ظاهر:** رابط آیفون به سبک برنامهٔ Phone با شخصی‌سازی، و برند Bat Sign.

فهرست کامل و فنی این اصلاحات برای سازندهٔ EZcall هم فرستاده شده است. همین توضیحات در خود برنامه‌ها هم آمده‌اند: در بخش **تنظیمات ← درباره برنامه**.

**حمایت مالی:** کیف پول‌های صفحهٔ «حمایت از سازندهٔ EZcall» در برنامه‌های اندروید متعلق به سازندهٔ اصلی EZcall هستند و کمک‌ها مستقیم به او می‌رسد. برای گزارش مشکل‌های خود Bat Sign از [Issues](https://github.com/mmhdih/BatSign/issues) استفاده کنید.

**مجوز:** کد تحت [مجوز MIT](LICENSE) است و اجزای دیگران مجوز خودشان را دارند ([فهرست](THIRD_PARTY.md)).

</div>
