package com.example.radio_app

import android.content.Intent
import android.os.Bundle
import es.antonborri.home_widget.HomeWidgetPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    
    private val CHANNEL = "com.example.radio_app/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Method channel for widget -> Flutter communication
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getWidgetAction" -> {
                    val action = intent?.data?.host
                    result.success(action)
                }
                else -> result.notImplemented()
            }
        }
        
        // Register HomeWidget plugin
        HomeWidgetPlugin.getInstance(this, flutterEngine)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        // Handle deep link from widget play button
        if (intent.data?.scheme == "radioapp" && intent.data?.host == "play") {
            // Flutter side handles this via HomeWidget callback
        }
    }
}
