package app.ezcall.android

import android.content.ActivityNotFoundException
import android.content.Intent
import android.os.Bundle
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.pm.PackageInfoCompat
import androidx.core.net.toUri
import androidx.core.view.ViewCompat
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import com.google.android.material.appbar.MaterialToolbar
import com.google.android.material.button.MaterialButton

/** Explains that Bat Sign is a fork of EZcall, what the fork changed, and who holds the rights. */
internal open class AboutActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)
        val layout = intent.getIntExtra("layout", 0)
        if (layout == 0) {
            finish()
            return
        }
        val screen = layoutInflater.inflate(layout, null)
        setContentView(screen)
        ViewCompat.setOnApplyWindowInsetsListener(screen) { view, insets ->
            val safe = insets.getInsets(WindowInsetsCompat.Type.systemBars() or WindowInsetsCompat.Type.displayCutout())
            view.setPadding(safe.left, safe.top, safe.right, safe.bottom)
            WindowInsetsCompat.CONSUMED
        }
        screen.findViewWithTag<MaterialToolbar>("aboutToolbar").setNavigationOnClickListener { finish() }
        runCatching { packageManager.getPackageInfo(packageName, 0) }.getOrNull()?.let { info ->
            screen.findViewWithTag<TextView>("aboutVersion").text =
                "Bat Sign ${info.versionName.orEmpty()} (${PackageInfoCompat.getLongVersionCode(info)})"
        }
        link(screen.findViewWithTag("aboutEzcall"), EZCALL_URL)
        link(screen.findViewWithTag("aboutBatsign"), BATSIGN_URL)
    }

    private fun link(button: MaterialButton, url: String) {
        button.setOnClickListener {
            try {
                startActivity(Intent(Intent.ACTION_VIEW, url.toUri()))
            } catch (_: ActivityNotFoundException) {
                button.text = button.hint
            }
        }
    }

    companion object {
        fun open(activity: AppCompatActivity, layout: Int, screen: Class<out AboutActivity> = AboutActivity::class.java) {
            activity.startActivity(Intent(activity, screen).putExtra("layout", layout))
        }

        const val EZCALL_URL = "https://github.com/ehsatn/EZcall"
        const val BATSIGN_URL = "https://github.com/mmhdih/BatSign"
    }
}
