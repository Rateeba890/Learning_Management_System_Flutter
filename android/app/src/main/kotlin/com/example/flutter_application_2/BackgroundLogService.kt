package com.example.flutter_application_2

import android.app.Service
import android.content.Intent
import android.os.IBinder
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

class BackgroundLogService : Service() {
    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action ?: "com.example.flutter_application_2.EXPLICIT_PROFILE_BROADCAST"
        Log.d("BackgroundLogService", "Service started for action: $action")

        val notification = NotificationCompat.Builder(this, "profile_notifications")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("Profile Broadcast Received")
            .setContentText("Explicit broadcast triggered the background service.")
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .build()

        NotificationManagerCompat.from(this).notify(1001, notification)

        stopSelf()
        return START_NOT_STICKY
    }
}
