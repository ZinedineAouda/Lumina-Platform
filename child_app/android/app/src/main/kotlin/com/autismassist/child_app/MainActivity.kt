package com.autismassist.child_app

import android.os.Bundle
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.autismassist.child_app/kiosk"
    private lateinit var kioskManager: KioskManager

    private var volumeReceiver: android.content.BroadcastReceiver? = null
    private var maxAllowedVolume: Int = -1

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        kioskManager = KioskManager(this)
        kioskManager.startKioskMode()
    }

    override fun onResume() {
        super.onResume()
        kioskManager.startKioskMode()
        registerVolumeReceiver()
    }

    override fun onPause() {
        super.onPause()
        unregisterVolumeReceiver()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startKiosk" -> {
                    kioskManager.startKioskMode()
                    result.success(true)
                }
                "stopKiosk" -> {
                    kioskManager.stopKioskMode()
                    result.success(true)
                }
                "openWiFiSettings" -> {
                    kioskManager.openWiFiSettings()
                    result.success(true)
                }
                "lockVolume" -> {
                    val maxPercent = call.argument<Int>("maxVolumePercent") ?: 65
                    lockVolume(maxPercent)
                    result.success(null)
                }
                "clearDeviceOwner" -> {
                    kioskManager.clearDeviceOwner()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun lockVolume(maxPercent: Int) {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as android.media.AudioManager
        val maxVolume = audioManager.getStreamMaxVolume(android.media.AudioManager.STREAM_MUSIC)
        maxAllowedVolume = (maxVolume * (maxPercent / 100.0)).toInt()
        
        // Set volume to target if it exceeds it
        if (audioManager.getStreamVolume(android.media.AudioManager.STREAM_MUSIC) > maxAllowedVolume) {
            audioManager.setStreamVolume(android.media.AudioManager.STREAM_MUSIC, maxAllowedVolume, 0)
        }
    }

    private fun registerVolumeReceiver() {
        if (volumeReceiver == null) {
            volumeReceiver = object : android.content.BroadcastReceiver() {
                override fun onReceive(context: Context, intent: Intent) {
                    if (intent.action == "android.media.VOLUME_CHANGED_ACTION" && maxAllowedVolume != -1) {
                        val audioManager = getSystemService(Context.AUDIO_SERVICE) as android.media.AudioManager
                        val currentVolume = audioManager.getStreamVolume(android.media.AudioManager.STREAM_MUSIC)
                        if (currentVolume > maxAllowedVolume) {
                            audioManager.setStreamVolume(android.media.AudioManager.STREAM_MUSIC, maxAllowedVolume, 0)
                        }
                    }
                }
            }
            val filter = IntentFilter("android.media.VOLUME_CHANGED_ACTION")
            registerReceiver(volumeReceiver, filter)
        }
    }

    private fun unregisterVolumeReceiver() {
        if (volumeReceiver != null) {
            unregisterReceiver(volumeReceiver)
            volumeReceiver = null
        }
    }
}
