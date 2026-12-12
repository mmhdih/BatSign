package app.ezcall.receiver

import android.Manifest.permission
import android.app.LocaleManager
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Bitmap
import android.os.Build
import android.os.LocaleList
import android.os.SystemClock
import android.util.Log
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.os.LocaleListCompat
import androidx.test.core.app.ActivityScenario
import androidx.test.platform.app.InstrumentationRegistry
import androidx.test.uiautomator.By
import androidx.test.uiautomator.BySelector
import androidx.test.uiautomator.UiDevice
import androidx.test.uiautomator.UiObject2
import androidx.test.uiautomator.UiScrollable
import androidx.test.uiautomator.UiSelector
import androidx.test.uiautomator.Until
import app.ezcall.android.PairKey
import app.ezcall.android.applyEzcallAppearance
import java.io.File
import java.util.Locale
import org.json.JSONObject
import org.junit.Assume.assumeTrue
import org.junit.Test

/**
 * Captures the Receiver screens used in the README with fictional demo data, in Persian and English, light theme.
 *
 * Runs only with the instrumentation argument batsignScreenshots=true, so the regular connected test job skips it:
 * ./gradlew :receiver:connectedDebugAndroidTest \
 *   -Pandroid.testInstrumentationRunnerArguments.batsignScreenshots=true \
 *   -Pandroid.testInstrumentationRunnerArguments.class=app.ezcall.receiver.ReadmeScreenshotTest
 *
 * PNGs go to the additionalTestOutputDir argument that AGP passes, so Gradle copies them to
 * receiver/build/outputs/connected_android_test_additional_output/. Each screen is best effort: a screen that
 * cannot be reached is logged and skipped so the others are still captured.
 */
class ReadmeScreenshotTest {
    private val instrumentation = InstrumentationRegistry.getInstrumentation()
    private val context = instrumentation.targetContext
    private val device = UiDevice.getInstance(instrumentation)
    private val arguments = InstrumentationRegistry.getArguments()
    private val state = ReceiverState
    private lateinit var language: String
    private lateinit var strings: Context
    private lateinit var demo: ReceiverData

    @Test fun captureReadmeScreens() {
        assumeTrue(arguments.getString("batsignScreenshots") == "true")
        val locales = applicationLocales()
        val pairing = PairKey(context)
        val hadPairing = pairing.exists()
        instrumentation.runOnMainSync { AppCompatDelegate.setDefaultNightMode(AppCompatDelegate.MODE_NIGHT_NO) }
        context.getSharedPreferences("support", Context.MODE_PRIVATE).edit().putBoolean("seen", true).commit()
        try {
            // Conversations need a saved pairing. Without Nearby devices access the relay service stays off,
            // so the demo data is not replaced by a real Bluetooth search.
            if (!hadPairing) pairing.save(PairKey.random())
            forEachLanguage { step("conversations") { captureConversations() } }
            if (!hadPairing) pairing.forget()
            grant(listOf(permission.BLUETOOTH_SCAN, permission.BLUETOOTH_CONNECT, permission.CAMERA) +
                (if (Build.VERSION.SDK_INT >= 33) listOf(permission.POST_NOTIFICATIONS) else emptyList()))
            listOf("cmd bluetooth_manager enable", "svc bluetooth enable").forEach { command ->
                runCatching { instrumentation.uiAutomation.executeShellCommand(command).close() }
            }
            forEachLanguage {
                step("main screens") { captureMainScreens() }
                step("phone tools") { capturePhoneTools() }
                step("pairing scan") { capturePairingScan() }
            }
        } finally {
            if (!hadPairing && pairing.exists()) pairing.forget()
            instrumentation.runOnMainSync {
                state.data = ReceiverData()
                state.paired = false
                state.connected = false
                state.phoneTools = null
                state.changed()
            }
            setLocale(locales)
            instrumentation.runOnMainSync { context.applyEzcallAppearance() }
        }
    }

    private fun forEachLanguage(block: () -> Unit) {
        for (tag in listOf("fa", "en")) {
            language = tag
            strings = context.createConfigurationContext(Configuration(context.resources.configuration)
                .apply { setLocale(Locale.forLanguageTag(tag)) })
            demo = demoData()
            setLocale(tag)
            ReceiverVault(context).save(demo)
            block()
        }
    }

    private fun captureConversations() {
        val sara = demo.contacts.first()
        val conversation = Intent(context, ConversationActivity::class.java)
            .putExtra("address", sara.numbers.single()).putExtra("name", sara.name)
        ActivityScenario.launch<ConversationActivity>(conversation).use {
            seedConnected()
            step("04-conversation") {
                see(By.text(demo.messages.first().body))
                capture("04-conversation")
            }
        }
        ActivityScenario.launch<ConversationActivity>(Intent(context, ConversationActivity::class.java)).use {
            seedConnected()
            step("05-new-message") {
                see(By.text(string(R.string.r_new_sms)))
                see(By.text(demo.contacts[1].name))
                capture("05-new-message")
            }
        }
    }

    private fun captureMainScreens() {
        ActivityScenario.launch(ReceiverActivity::class.java).use {
            seedConnected()
            step("01-calls") {
                see(By.text(string(R.string.r_status_connected)))
                see(By.text(demo.contacts[1].name))
                capture("01-calls")
            }
            step("02-keypad") {
                see(By.desc(string(R.string.r_new_call))).click()
                val number = see(By.clazz("android.widget.EditText"))
                number.text = "+989125550104"
                device.waitForIdle()
                capture("02-keypad")
                device.pressBack()
                see(By.desc(string(R.string.r_messages)))
            }
            step("03-messages") {
                see(By.desc(string(R.string.r_messages))).click()
                see(By.text(demo.messages.first().body))
                capture("03-messages")
            }
            step("06-contacts") {
                see(By.desc(string(R.string.ez_contacts))).click()
                see(By.text(string(R.string.r_contact_all)))
                capture("06-contacts")
            }
            step("07-contact-detail") {
                see(By.text(demo.contacts.first().name)).click()
                see(By.text(string(R.string.r_contact_numbers)))
                capture("07-contact-detail")
                device.pressBack()
                device.wait(Until.gone(By.text(string(R.string.r_contact_numbers))), 5_000)
            }
            step("08-settings") {
                see(By.desc(string(R.string.r_calls))).click()
                see(By.desc(string(R.string.ez_settings))).click()
                see(By.text(string(R.string.r_settings_connection)))
                capture("08-settings")
                device.pressBack()
                see(By.desc(string(R.string.r_calls)))
            }
            step("11-about") {
                see(By.desc(string(R.string.ez_settings))).click()
                if (!device.hasObject(By.text(string(R.string.ez_about_title)))) {
                    runCatching {
                        UiScrollable(UiSelector().scrollable(true)).scrollIntoView(UiSelector().text(string(R.string.ez_about_title)))
                    }
                }
                see(By.text(string(R.string.ez_about_title))).click()
                see(By.text(string(R.string.ez_about_rights_heading)))
                capture("11-about")
                device.pressBack()
                device.pressBack()
                see(By.desc(string(R.string.r_calls)))
            }
            step("09-connection") {
                seed { connected = false; detail = "" }
                see(By.text(string(R.string.r_status_disconnected)))
                capture("09-connection")
                seed { connected = true }
            }
            step("20-welcome") {
                seed { paired = false; connected = false }
                see(By.text(string(R.string.r_scan_qr)))
                capture("20-welcome")
            }
        }
    }

    private fun capturePhoneTools() {
        val operator = if (language == "fa") "اپراتور نمونه" else "Demo Mobile"
        seed {
            phoneTools = JSONObject("""{
                "phone_allowed":true,"radio_allowed":true,"radio_ready":true,
                "airplane":false,"bt_tether":false,"data_sim":1,"can_data_sim":true,
                "find":true,"ringer":"normal","ringer_modes":["normal","vibrate","silent"],
                "lines":[{"id":1,"label":"SIM 1 · $operator","signal":4,"network":13,"maximum":5,"choices":[4,5],"ussd":true,"menu":true}]
            }""")
        }
        ActivityScenario.launch<PhoneToolsActivity>(Intent(context, PhoneToolsActivity::class.java)).use {
            step("10-phone-tools") {
                see(By.textContains(operator))
                capture("10-phone-tools")
            }
        }
    }

    private fun capturePairingScan() {
        seed { paired = false; connected = false }
        ActivityScenario.launch<PairingScannerActivity>(Intent(context, PairingScannerActivity::class.java)).use {
            step("21-pairing-scan") {
                see(By.text(string(R.string.r_choose_qr)))
                // Give the emulated camera time to show its preview before the capture.
                SystemClock.sleep(3_000)
                capture("21-pairing-scan")
            }
        }
    }

    private fun seedConnected() = seed {
        data = demo
        paired = true
        connected = true
        detail = ""
        canDial = true
        canControl = true
        canSendSms = true
        canWriteContacts = true
        audioMode = "two_way"
        senderBattery = 82
        senderNetworkAllowed = true
        senderInternet = true
        lastSyncedAt = System.currentTimeMillis() - 120_000
    }

    private fun seed(update: ReceiverState.() -> Unit) = instrumentation.runOnMainSync {
        state.update()
        state.changed()
    }

    /** Fictional people and numbers from the reserved 555 range; nothing here belongs to a real person. */
    private fun demoData(): ReceiverData {
        val persian = language == "fa"
        fun pick(english: String, farsi: String) = if (persian) farsi else english
        val people = listOf(
            pick("Sara Ahmadi", "سارا احمدی"), pick("Reza Karimi", "رضا کریمی"), pick("Maryam Rahimi", "مریم رحیمی"),
            pick("Ali Moradi", "علی مرادی"), pick("Negar Sadeghi", "نگار صادقی"), pick("Omid Nouri", "امید نوری")
        )
        val contacts = people.mapIndexed { index, name ->
            ReceivedContact("demo-$index", name, listOf(String.format(Locale.ROOT, "+98 912 555 01%02d", index + 1)),
                revision = "readme")
        }
        fun number(index: Int) = contacts[index].numbers.single()
        val now = System.currentTimeMillis()
        val minute = 60_000L
        val messages = listOf(
            ReceivedSms("m1", number(0), pick("Great, I'll bring the tickets.", "عالیه، بلیت‌ها رو میارم."), now - 4 * minute, "in", read = false),
            ReceivedSms("m2", number(0), pick("Yes, see you at 6.", "آره، ساعت ۶ می‌بینمت."), now - 9 * minute, "out"),
            ReceivedSms("m3", number(0), pick("Are we still on for tonight?", "امشب قرارمون سر جاشه؟"), now - 12 * minute, "in", read = true),
            ReceivedSms("m4", number(1), pick("The package arrived this morning.", "بسته امروز صبح رسید."), now - 70 * minute, "in", read = true),
            ReceivedSms("m5", number(2), pick("Call me when you're free.", "هر وقت آزاد شدی زنگ بزن."), now - 3 * 60 * minute, "in", read = false),
            ReceivedSms("m6", number(3), pick("Thanks for the update!", "ممنون از خبرت!"), now - 26 * 60 * minute, "out"),
            ReceivedSms("m7", number(4), pick("Your table for four is confirmed.", "میز چهارنفره رزرو شد."), now - 50 * 60 * minute, "in", read = true)
        )
        val calls = listOf(
            ReceivedCall("c1", number(1), now - 25 * minute, "ended", simulated = false, kind = CallKind.INCOMING, duration = 245),
            ReceivedCall("c2", number(0), now - 95 * minute, "ended", simulated = false, kind = CallKind.OUTGOING, duration = 62),
            ReceivedCall("c3", number(2), now - 4 * 60 * minute, "ended", simulated = false, kind = CallKind.MISSED),
            ReceivedCall("c4", "+98 912 555 0199", now - 7 * 60 * minute, "ended", simulated = false, kind = CallKind.MISSED),
            ReceivedCall("c5", number(3), now - 27 * 60 * minute, "ended", simulated = false, kind = CallKind.INCOMING, duration = 418),
            ReceivedCall("c6", number(5), now - 49 * 60 * minute, "ended", simulated = false, kind = CallKind.OUTGOING, duration = 130)
        )
        return ReceiverData(contacts = contacts, messages = messages, importedCalls = calls, country = "IR",
            favoriteContacts = setOf("demo-0", "demo-2"), smsLocal = SmsLocal(pinned = setOf(number(0))))
    }

    private fun string(id: Int) = strings.getString(id)

    private fun see(selector: BySelector): UiObject2 =
        requireNotNull(device.wait(Until.findObject(selector), 8_000)) { "Not on screen: $selector" }

    private fun step(name: String, block: () -> Unit) {
        runCatching(block).onFailure { Log.w(TAG, "Skipped $name ($language)", it) }
    }

    private fun capture(name: String) {
        device.waitForIdle()
        SystemClock.sleep(600)
        val image = requireNotNull(instrumentation.uiAutomation.takeScreenshot()) { "No screenshot for $name" }
        val directory = arguments.getString("additionalTestOutputDir")?.let(::File)
            ?: File(context.getExternalFilesDir(null), "readme-screenshots")
        directory.mkdirs()
        File(directory, "android-receiver-$language-$name.png").outputStream().use {
            image.compress(Bitmap.CompressFormat.PNG, 100, it)
        }
        image.recycle()
    }

    private fun grant(permissions: List<String>) = permissions.forEach { name ->
        runCatching { instrumentation.uiAutomation.grantRuntimePermission(context.packageName, name) }
            .onFailure { Log.w(TAG, "Could not grant $name", it) }
    }

    private fun applicationLocales(): String = if (Build.VERSION.SDK_INT >= 33) {
        context.getSystemService(LocaleManager::class.java).applicationLocales.toLanguageTags()
    } else AppCompatDelegate.getApplicationLocales().toLanguageTags()

    private fun setLocale(tags: String) = instrumentation.runOnMainSync {
        if (Build.VERSION.SDK_INT >= 33) {
            context.getSystemService(LocaleManager::class.java).applicationLocales = LocaleList.forLanguageTags(tags)
        } else AppCompatDelegate.setApplicationLocales(LocaleListCompat.forLanguageTags(tags))
    }

    private companion object {
        const val TAG = "ReadmeScreenshots"
    }
}
