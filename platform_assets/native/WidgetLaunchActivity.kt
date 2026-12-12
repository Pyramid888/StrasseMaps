package com.pyramid.strasse

import android.app.Activity
import android.content.Intent
import android.os.Bundle

/**
 * Receives HomeWidget's explicit click PendingIntent without adding a second
 * visible launcher icon. It forwards the exact widget URL to Flutter's
 * MainActivity so HomeWidget and app_links can process the launch normally.
 */
class WidgetLaunchActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val widgetIntent = intent
        val mainIntent = Intent(this, MainActivity::class.java).apply {
            action = widgetIntent.action
            data = widgetIntent.data
            widgetIntent.categories?.forEach { addCategory(it) }
            flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }

        startActivity(mainIntent)
        finish()
    }
}
