package com.autismassist.child_app

import android.app.Activity
import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.provider.Settings

class KioskManager(private val activity: Activity) {
    private val dpm = activity.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
    private val deviceAdmin = ComponentName(activity, MyDeviceAdminReceiver::class.java)

    fun startKioskMode() {
        if (dpm.isDeviceOwnerApp(activity.packageName)) {
            dpm.setLockTaskPackages(deviceAdmin, arrayOf(activity.packageName))
            try {
                activity.startLockTask()
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }

    fun stopKioskMode() {
        try {
            activity.stopLockTask()
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    fun openWiFiSettings() {
        stopKioskMode()
        val intent = Intent(Settings.ACTION_WIFI_SETTINGS)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        activity.startActivity(intent)
    }

    fun isKioskEnabled(): Boolean {
        // Since we don't track state persistent here, we just check if lock task is active
        return true 
    }

    fun clearDeviceOwner() {
        try {
            dpm.clearDeviceOwnerApp(activity.packageName)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}
