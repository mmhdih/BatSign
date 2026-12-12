package app.ezcall.receiver

import app.ezcall.android.AboutActivity

/** The About page, which still hands over to the incoming-call screen when a call rings. */
internal class ReceiverAboutActivity : AboutActivity() {
    private val onCall = { presentRingingCall() }

    override fun onStart() {
        super.onStart()
        ReceiverState.listeners.add(onCall)
    }

    override fun onPostResume() {
        super.onPostResume()
        onCall()
    }

    override fun onStop() {
        ReceiverState.listeners.remove(onCall)
        super.onStop()
    }
}
