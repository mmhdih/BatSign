package app.ezcall.android

import android.Manifest.permission
import android.app.LocaleManager
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Bitmap
import android.os.Build
import android.os.LocaleList
import android.os.SystemClock
import android.util.Base64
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
import java.io.File
import java.util.Locale
import org.junit.Assume.assumeTrue
import org.junit.Test

/**
 * Captures the Sender screens used in the README with fictional demo data, in Persian and English, light theme.
 *
 * Runs only with the instrumentation argument batsignScreenshots=true, so the regular connected test job skips it:
 * ./gradlew :app:connectedDebugAndroidTest \
 *   -Pandroid.testInstrumentationRunnerArguments.batsignScreenshots=true \
 *   -Pandroid.testInstrumentationRunnerArguments.class=app.ezcall.android.ReadmeScreenshotTest
 *
 * PNGs go to the additionalTestOutputDir argument that AGP passes, so Gradle copies them to
 * app/build/outputs/connected_android_test_additional_output/. Each screen is best effort: a screen that cannot
 * be reached is logged and skipped so the others are still captured.
 */
class ReadmeScreenshotTest {
    private val instrumentation = InstrumentationRegistry.getInstrumentation()
    private val context = instrumentation.targetContext
    private val device = UiDevice.getInstance(instrumentation)
    private val arguments = InstrumentationRegistry.getArguments()
    private lateinit var language: String
    private lateinit var strings: Context

    @Test fun captureReadmeScreens() {
        assumeTrue(arguments.getString("batsignScreenshots") == "true")
        val locales = applicationLocales()
        val relay = RelayState.current
        val preferences = listOf("MainActivity", "sharing", "support").associateWith { name ->
            context.getSharedPreferences(name, Context.MODE_PRIVATE).all.toMap()
        }
        grantDemoPermissions()
        instrumentation.runOnMainSync { AppCompatDelegate.setDefaultNightMode(AppCompatDelegate.MODE_NIGHT_NO) }
        try {
            // The first pass on a fresh emulator can be interrupted by one-time system prompts, so Persian runs again last.
            for (tag in listOf("fa", "en", "fa")) {
                language = tag
                strings = context.createConfigurationContext(Configuration(context.resources.configuration)
                    .apply { setLocale(Locale.forLanguageTag(tag)) })
                setLocale(tag)
                context.getSharedPreferences("support", Context.MODE_PRIVATE).edit().putBoolean("seen", true).commit()
                step("welcome") { captureWelcome() }
                step("main screens") { captureMainScreens() }
            }
        } finally {
            instrumentation.runOnMainSync { RelayState.set(relay) }
            preferences.forEach { (name, values) -> restore(name, values) }
            setLocale(locales)
            instrumentation.runOnMainSync { context.applyEzcallAppearance() }
        }
    }

    private fun captureWelcome() {
        context.getSharedPreferences("MainActivity", Context.MODE_PRIVATE).edit().clear().commit()
        instrumentation.runOnMainSync { RelayState.set(RelayState()) }
        ActivityScenario.launch<MainActivity>(launchIntent()).use {
            step("08-welcome") {
                see(By.text(string(R.string.s_ui_start_guide)))
                capture("08-welcome")
            }
            step("09-guide") {
                see(By.text(string(R.string.s_ui_start_guide))).click()
                see(By.text(string(R.string.ez_pair_phones)))
                capture("09-guide")
            }
        }
    }

    private fun captureMainScreens() {
        context.getSharedPreferences("MainActivity", Context.MODE_PRIVATE).edit()
            .putString("senderGuideStep", "done").commit()
        context.getSharedPreferences("sharing", Context.MODE_PRIVATE).edit().apply {
            listOf(Feature.CALLS, Feature.CALLER, Feature.CALL_HISTORY, Feature.CONTROL, Feature.SMS, Feature.SEND_SMS,
                Feature.CONTACTS).forEach { putBoolean(it.name, true) }
        }.commit()
        instrumentation.runOnMainSync { RelayState.set(RelayState()) }
        ActivityScenario.launch<MainActivity>(launchIntent()).use {
            step("02-connection") {
                see(By.text(string(R.string.s_show_qr)))
                capture("02-connection")
            }
            step("03-pairing-qr") {
                // A fictional, random pairing code: it is never advertised because no relay runs in this test.
                val code = "xcall:v1:" + Base64.encodeToString(PairKey.random(),
                    Base64.URL_SAFE or Base64.NO_PADDING or Base64.NO_WRAP)
                instrumentation.runOnMainSync {
                    RelayState.set(RelayState(running = true, qr = code,
                        pairingExpiresAt = SystemClock.elapsedRealtime() + 118_000))
                }
                see(By.desc(string(R.string.s_qr_label)))
                capture("03-pairing-qr")
            }
            step("01-home") {
                instrumentation.runOnMainSync {
                    RelayState.set(RelayState(running = true, connected = true, tested = true, receivers = listOf(
                        ReceiverDevice("demo-receiver-pixel", demoName("Pixel 8", "پیکسل ۸"), connected = true,
                            paused = false, platform = ReceiverPlatform.ANDROID),
                        ReceiverDevice("demo-receiver-iphone", demoName("Maryam's iPhone", "آیفون مریم"), connected = false,
                            paused = false, platform = ReceiverPlatform.IOS)
                    )))
                }
                see(By.text(string(R.string.s_paired_devices)))
                capture("01-home")
            }
            step("04-sharing") {
                see(By.desc(string(R.string.s_ui_sharing_tab))).click()
                see(By.text(string(R.string.s_sharing_intro)))
                capture("04-sharing")
            }
            step("06-call-audio") {
                see(By.desc(string(R.string.s_ui_audio_tab))).click()
                see(By.text(string(R.string.s_call_audio)))
                capture("06-call-audio")
            }
            step("07-audio-setup") {
                scrollTo(string(R.string.s_setup_audio)).click()
                see(By.text(string(R.string.s_ui_audio_setup_methods)))
                capture("07-audio-setup")
                device.pressBack()
            }
            step("05-settings") {
                see(By.desc(string(R.string.s_connection))).click()
                see(By.desc(string(R.string.ez_settings))).click()
                see(By.text(string(R.string.ez_language)))
                capture("05-settings")
            }
            step("10-support") {
                scrollTo(string(R.string.ez_support_title)).click()
                see(By.text(string(R.string.ez_support_star)))
                capture("10-support")
                device.pressBack()
            }
            step("11-about") {
                scrollTo(string(R.string.ez_about_title)).click()
                see(By.text(string(R.string.ez_about_rights_heading)))
                capture("11-about")
                device.pressBack()
            }
        }
    }

    private fun launchIntent() = Intent(context, MainActivity::class.java)
        .putExtra(MainActivity.ALLOW_PAIRING_SCREENSHOTS, true)

    private fun demoName(english: String, persian: String) = if (language == "fa") persian else english

    private fun string(id: Int) = strings.getString(id)

    private fun see(selector: BySelector): UiObject2 =
        requireNotNull(device.wait(Until.findObject(selector), 8_000)) { "Not on screen: $selector" }

    private fun scrollTo(text: String): UiObject2 {
        if (!device.hasObject(By.text(text))) {
            runCatching { UiScrollable(UiSelector().scrollable(true)).scrollIntoView(UiSelector().text(text)) }
        }
        return see(By.text(text))
    }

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
        File(directory, "android-sender-$language-$name.png").outputStream().use {
            image.compress(Bitmap.CompressFormat.PNG, 100, it)
        }
        image.recycle()
    }

    private fun grantDemoPermissions() {
        val requested = listOf(permission.READ_PHONE_STATE, permission.READ_CALL_LOG, permission.ANSWER_PHONE_CALLS,
            permission.CALL_PHONE, permission.READ_SMS, permission.RECEIVE_SMS, permission.SEND_SMS,
            permission.READ_CONTACTS, permission.WRITE_CONTACTS) +
            (if (Build.VERSION.SDK_INT >= 33) listOf(permission.POST_NOTIFICATIONS) else emptyList())
        requested.forEach { name ->
            runCatching { instrumentation.uiAutomation.grantRuntimePermission(context.packageName, name) }
                .onFailure { Log.w(TAG, "Could not grant $name", it) }
        }
    }

    private fun restore(name: String, values: Map<String, *>) {
        val editor = context.getSharedPreferences(name, Context.MODE_PRIVATE).edit().clear()
        values.forEach { (key, value) ->
            when (value) {
                is Boolean -> editor.putBoolean(key, value)
                is Int -> editor.putInt(key, value)
                is Long -> editor.putLong(key, value)
                is Float -> editor.putFloat(key, value)
                is String -> editor.putString(key, value)
                is Set<*> -> editor.putStringSet(key, value.filterIsInstance<String>().toSet())
            }
        }
        editor.commit()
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
