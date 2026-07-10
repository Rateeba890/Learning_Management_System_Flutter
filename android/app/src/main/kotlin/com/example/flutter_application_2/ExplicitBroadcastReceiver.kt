package com.example.flutter_application_2

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class ExplicitBroadcastReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Log.d("ExplicitBroadcastReceiver", "Received explicit broadcast: ${intent.action}")

        val serviceIntent = Intent(context, BackgroundLogService::class.java).apply {
            action = intent.action
        }

        context.startService(serviceIntent)
    }
}
