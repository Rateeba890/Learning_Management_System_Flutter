package com.example.flutter_application_2

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.flutter_application_2/broadcast"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannel()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "sendExplicitBroadcast" -> {
                    sendExplicitBroadcast()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "profile_notifications",
                "Profile Notifications",
                NotificationManager.IMPORTANCE_DEFAULT
            )
            channel.description = "Notifications used for profiling and background events"
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    private fun sendExplicitBroadcast() {
        val intent = Intent().apply {
            setClassName(this@MainActivity, "com.example.flutter_application_2.ExplicitBroadcastReceiver")
            action = "com.example.flutter_application_2.EXPLICIT_PROFILE_BROADCAST"
        }
        sendBroadcast(intent)
    }
}
