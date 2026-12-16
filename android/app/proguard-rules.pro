# TikTok App Events SDK: its optional in-app-purchase auto-tracking references
# Google Play Billing, which the SDK declares compileOnly. This app does not use
# Play Billing, so those classes are intentionally absent.
-dontwarn com.android.billingclient.**
