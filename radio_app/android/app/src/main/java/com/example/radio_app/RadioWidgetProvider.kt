package com.example.radio_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

/**
 * Android Home Screen Widget Provider for Radio App
 * Handles widget updates and button click events
 */
class RadioWidgetProvider : AppWidgetProvider() {

    companion object {
        const val ACTION_PLAY = "com.example.radio_app.ACTION_PLAY"
        const val ACTION_PAUSE = "com.example.radio_app.ACTION_PAUSE"
        const val ACTION_STOP = "com.example.radio_app.ACTION_STOP"
        const val PREFS_NAME = "HomeWidgetPreferences"
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        when (intent.action) {
            ACTION_PLAY -> {
                // Launch app with play action
                val launchIntent = context.packageManager
                    .getLaunchIntentForPackage(context.packageName)?.apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        data = Uri.parse("radioapp://play")
                    }
                launchIntent?.let { context.startActivity(it) }

                // Notify Flutter via HomeWidget callback
                HomeWidgetPlugin.sendCallback(context, Uri.parse("homewidget://play"))
            }

            ACTION_PAUSE -> {
                HomeWidgetPlugin.sendCallback(context, Uri.parse("homewidget://pause"))
            }

            ACTION_STOP -> {
                HomeWidgetPlugin.sendCallback(context, Uri.parse("homewidget://stop"))
            }
        }

        // Refresh widget UI after action
        val appWidgetManager = AppWidgetManager.getInstance(context)
        val widgetIds = appWidgetManager.getAppWidgetIds(
            android.content.ComponentName(context, RadioWidgetProvider::class.java)
        )
        for (id in widgetIds) {
            updateAppWidget(context, appWidgetManager, id)
        }
    }

    private fun updateAppWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        val widgetData = HomeWidgetPlugin.getData(context)

        val stationName = widgetData.getString("station_name", "No Station Selected")
        val isPlaying = widgetData.getBoolean("is_playing", false)
        val logoUrl = widgetData.getString("station_logo", "")

        val views = RemoteViews(context.packageName, R.layout.radio_widget_layout)

        // Set station name
        views.setTextViewText(R.id.widget_station_name, stationName)

        // Set status text
        views.setTextViewText(
            R.id.widget_status,
            if (isPlaying) "▶ Playing" else "⏸ Paused"
        )

        // Set play/pause button icon
        if (isPlaying) {
            views.setImageViewResource(R.id.widget_play_pause_btn, R.drawable.ic_widget_pause)
        } else {
            views.setImageViewResource(R.id.widget_play_pause_btn, R.drawable.ic_widget_play)
        }

        // Play/Pause button intent
        val playPauseIntent = Intent(context, RadioWidgetProvider::class.java).apply {
            action = if (isPlaying) ACTION_PAUSE else ACTION_PLAY
        }
        val playPausePendingIntent = PendingIntent.getBroadcast(
            context, 0, playPauseIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_play_pause_btn, playPausePendingIntent)

        // Stop button intent
        val stopIntent = Intent(context, RadioWidgetProvider::class.java).apply {
            action = ACTION_STOP
        }
        val stopPendingIntent = PendingIntent.getBroadcast(
            context, 1, stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_stop_btn, stopPendingIntent)

        // Open app on widget tap
        val openAppIntent = context.packageManager
            .getLaunchIntentForPackage(context.packageName)?.apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
        val openAppPendingIntent = PendingIntent.getActivity(
            context, 2, openAppIntent ?: Intent(),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_station_name, openAppPendingIntent)
        views.setOnClickPendingIntent(R.id.widget_logo, openAppPendingIntent)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }
}
