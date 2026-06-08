package com.janus.app

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.janus.app/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateWidget" -> {
                        triggerWidgetUpdate()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Sends an APPWIDGET_UPDATE broadcast so Android immediately re-calls
     * JanusWidget.onUpdate(), picking up the freshly written SharedPreferences data.
     */
    private fun triggerWidgetUpdate() {
        val manager = AppWidgetManager.getInstance(this)
        val componentName = ComponentName(this, JanusWidget::class.java)
        val ids = manager.getAppWidgetIds(componentName)
        if (ids.isNotEmpty()) {
            val intent = Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                setClass(this@MainActivity, JanusWidget::class.java)
            }
            sendBroadcast(intent)
        }
    }
}
