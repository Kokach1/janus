package com.janus.app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.util.Log
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

class JanusWidget : AppWidgetProvider() {

    companion object {
        private const val TAG = "JanusWidget"
        private val PERIOD_TIMES = arrayOf("09:00", "10:00", "11:05", "13:00", "14:00", "15:05")
        private val NAME_IDS = intArrayOf(
            R.id.period1_name, R.id.period2_name, R.id.period3_name,
            R.id.period4_name, R.id.period5_name, R.id.period6_name
        )
        private val TIME_IDS = intArrayOf(
            R.id.period1_time, R.id.period2_time, R.id.period3_time,
            R.id.period4_time, R.id.period5_time, R.id.period6_time
        )
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateSingleWidget(context, appWidgetManager, appWidgetId)
        }
    }

    private fun updateSingleWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        try {
            val views = RemoteViews(context.packageName, R.layout.janus_widget)

            // SharedPreferences written by Flutter (flutter_ prefix is applied automatically by
            // the shared_preferences plugin, so we read from "FlutterSharedPreferences").
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

            val today = Calendar.getInstance()
            val dateFormat = SimpleDateFormat("EEE, MMM d", Locale.getDefault())
            val dateString = dateFormat.format(today.time)

            // Map Android day-of-week to our Mon=1..Fri=5 scheme; 0 = weekend
            val ourDay = when (today.get(Calendar.DAY_OF_WEEK)) {
                Calendar.MONDAY    -> 1
                Calendar.TUESDAY   -> 2
                Calendar.WEDNESDAY -> 3
                Calendar.THURSDAY  -> 4
                Calendar.FRIDAY    -> 5
                else               -> 0
            }

            if (ourDay == 0) {
                // Weekend — show a friendly message and blank periods
                views.setTextViewText(R.id.widget_date, "$dateString  •  Weekend")
                for (i in 0..5) {
                    views.setTextViewText(TIME_IDS[i], PERIOD_TIMES[i])
                    views.setTextViewText(NAME_IDS[i], "—")
                }
            } else {
                views.setTextViewText(R.id.widget_date, dateString)
                for (i in 0..5) {
                    views.setTextViewText(TIME_IDS[i], PERIOD_TIMES[i])
                    // Flutter stores: "flutter.widget_day{day}_period{index}" (0-indexed period)
                    val key = "flutter.widget_day${ourDay}_period${i}"
                    val name = prefs.getString(key, null)?.takeIf { it.isNotBlank() } ?: "Free"
                    views.setTextViewText(NAME_IDS[i], name)
                }
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)

        } catch (e: Exception) {
            Log.e(TAG, "Failed to update widget: ${e.message}", e)
            // Show a safe fallback so the user sees Janus branding instead of Android's error UI
            try {
                val fallback = RemoteViews(context.packageName, R.layout.janus_widget)
                fallback.setTextViewText(R.id.widget_date, "Open Janus to sync")
                for (id in NAME_IDS) fallback.setTextViewText(id, "—")
                for (i in TIME_IDS.indices) fallback.setTextViewText(TIME_IDS[i], PERIOD_TIMES[i])
                appWidgetManager.updateAppWidget(appWidgetId, fallback)
            } catch (fallbackEx: Exception) {
                Log.e(TAG, "Fallback update also failed: ${fallbackEx.message}", fallbackEx)
            }
        }
    }
}
