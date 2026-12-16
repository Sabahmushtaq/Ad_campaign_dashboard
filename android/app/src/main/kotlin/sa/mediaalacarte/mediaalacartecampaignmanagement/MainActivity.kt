package sa.mediaalacarte.mediaalacartecampaignmanagement

import com.tiktok.TikTokBusinessSdk
import com.tiktok.appevents.base.EventName
import com.tiktok.appevents.contents.TTAddToCartEvent
import com.tiktok.appevents.contents.TTAddToWishlistEvent
import com.tiktok.appevents.contents.TTCheckoutEvent
import com.tiktok.appevents.contents.TTContentParams
import com.tiktok.appevents.contents.TTContentsEvent
import com.tiktok.appevents.contents.TTContentsEventConstants
import com.tiktok.appevents.contents.TTPurchaseEvent
import com.tiktok.appevents.contents.TTViewContentEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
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
                        "trackStandardEvent" -> {
                            // e.g. ADD_PAYMENT_INFO, RATE, LAUNCH_APP (EventName enum constant).
                            val name = call.argument<String>("name").orEmpty()
                            val eventName = EventName.entries.firstOrNull { it.name == name }
                            if (eventName == null) {
                                result.error("invalid_args", "Unknown TikTok event: $name", null)
                                return@setMethodCallHandler
                            }
                            TikTokBusinessSdk.trackTTEvent(eventName)
                            result.success(null)
                        }
                        "trackContentsEvent" -> {
                            val event = buildContentsEvent(call)
                            if (event == null) {
                                result.error("invalid_args", "Bad contents event: ${call.arguments}", null)
                                return@setMethodCallHandler
                            }
                            TikTokBusinessSdk.trackTTEvent(event)
                            result.success(null)
                        }
                        "identify" -> {
                            TikTokBusinessSdk.identify(
                                call.argument<String>("externalId"),
                                call.argument<String>("externalUserName"),
                                call.argument<String>("phoneNumber"),
                                call.argument<String>("email"),
                            )
                            result.success(null)
                        }
                        "logout" -> {
                            TikTokBusinessSdk.logout()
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

    /**
     * Builds a TikTok contents event (Checkout, AddToCart, ViewContent, AddToWishlist, Purchase)
     * from the channel arguments. Returns null if the type or currency is unknown.
     */
    private fun buildContentsEvent(call: MethodCall): TTContentsEvent? {
        val builder: TTContentsEvent.Builder = when (call.argument<String>("type")) {
            "checkout" -> TTCheckoutEvent.newBuilder()
            "add_to_cart" -> TTAddToCartEvent.newBuilder()
            "view_content" -> TTViewContentEvent.newBuilder()
            "add_to_wishlist" -> TTAddToWishlistEvent.newBuilder()
            "purchase" -> TTPurchaseEvent.newBuilder()
            else -> return null
        }

        call.argument<String>("description")?.let { builder.setDescription(it) }
        call.argument<String>("currency")?.let { code ->
            val currency = TTContentsEventConstants.Currency.entries
                .firstOrNull { it.name == code.uppercase() } ?: return null
            builder.setCurrency(currency)
        }
        call.argument<Number>("value")?.let { builder.setValue(it.toDouble()) }
        call.argument<String>("contentType")?.let { builder.setContentType(it) }

        val contents = call.argument<List<Map<String, Any?>>>("contents").orEmpty().map { item ->
            TTContentParams.newBuilder().apply {
                (item["contentId"] as? String)?.let { setContentId(it) }
                (item["contentCategory"] as? String)?.let { setContentCategory(it) }
                (item["brand"] as? String)?.let { setBrand(it) }
                (item["price"] as? Number)?.let { setPrice(it.toFloat()) }
                (item["quantity"] as? Number)?.let { setQuantity(it.toInt()) }
                (item["contentName"] as? String)?.let { setContentName(it) }
            }.build()
        }
        if (contents.isNotEmpty()) builder.setContents(*contents.toTypedArray())

        return builder.build()
    }

    companion object {
        private const val TIKTOK_CHANNEL = "sa.mediaalacarte/tiktok_app_events"
    }
}
