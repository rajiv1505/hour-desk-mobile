package com.webcreta.hoursdesk.chat

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createMessageChannel()
    }

    /**
     * The channel chat notifications arrive on (the server names it in every message). High importance so a new message shows as a
     * banner with sound. Android lets people change sound and vibration per channel in the phone's settings.
     */
    private fun createMessageChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel("chat_messages", "Messages", NotificationManager.IMPORTANCE_HIGH)
        channel.description = "New chat messages"
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }
}
