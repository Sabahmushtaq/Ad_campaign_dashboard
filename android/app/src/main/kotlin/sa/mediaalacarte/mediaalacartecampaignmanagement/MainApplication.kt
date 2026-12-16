package sa.mediaalacarte.mediaalacartecampaignmanagement

import android.app.Application
import android.util.Log
import com.tiktok.TikTokBusinessSdk
import com.tiktok.TikTokBusinessSdk.TTConfig

class MainApplication : Application() {

    override fun onCreate() {
        super.onCreate()
        initTikTok()
    }

    /**
     * Starts the TikTok App Events SDK when the process starts, before Flutter,
     * so install (InstallApp) and launch (LaunchAPP) events are logged automatically.
     * Any failure is logged and swallowed: analytics must never stop the app from opening.
     */
    private fun initTikTok() {
        val ttAppId = BuildConfig.TIKTOK_APP_ID
        val appSecret = BuildConfig.TIKTOK_APP_SECRET
        if (ttAppId.isEmpty() || appSecret.isEmpty()) {
            Log.w(TAG, "TikTok credentials missing (android/tiktok.properties); SDK not started")
            return
        }
        try {
            val config = TTConfig(this, appSecret)
                .setAppId(packageName)
                .setTTAppId(ttAppId)
            if (BuildConfig.DEBUG) {
                // Debug events show up in TikTok Events Manager > Test Events.
                config.openDebugMode().setLogLevel(TikTokBusinessSdk.LogLevel.DEBUG)
            }
            TikTokBusinessSdk.initializeSdk(config, object : TikTokBusinessSdk.TTInitCallback {
                override fun success() {
                    Log.i(TAG, "TikTok SDK initialized")
                }

                override fun fail(code: Int, msg: String?) {
                    Log.w(TAG, "TikTok SDK init failed ($code): $msg")
                }
            })
        } catch (t: Throwable) {
            Log.e(TAG, "TikTok SDK init crashed", t)
        }
    }

    companion object {
        private const val TAG = "TikTokAppEvents"
    }
}
