package sa.mediaalacarte.mediaalacartecampaignmanagement

import com.tiktok.TikTokBusinessSdk
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Bridge for lib/core/utils/tiktok_app_events_service.dart
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TIKTOK_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (!TikTokBusinessSdk.isInitialized()) {
                    result.error("not_initialized", "TikTok SDK is not initialized", null)
                    return@setMethodCallHandler
                }
                try {
                    when (call.method) {
                        "trackEvent" -> {
                            val name = call.argument<String>("name")
                            if (name.isNullOrEmpty()) {
                                result.error("invalid_args", "Event name is required", null)
                                return@setMethodCallHandler
                            }
                            val props = call.argument<Map<String, Any?>>("properties")
                            if (props.isNullOrEmpty()) {
                                TikTokBusinessSdk.trackEvent(name)
                            } else {
                                TikTokBusinessSdk.trackEvent(name, JSONObject(props))
                            }
                            result.success(null)
                        }
                        "flush" -> {
                            TikTokBusinessSdk.flush()
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (t: Throwable) {
                    result.error("tiktok_error", t.message, null)
                }
            }
    }

    companion object {
        private const val TIKTOK_CHANNEL = "sa.mediaalacarte/tiktok_app_events"
    }
}
