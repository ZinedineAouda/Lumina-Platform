# 📱 Lumina Connect — Child App Setup Guide

This guide covers the full setup process for the Lumina Connect (Child) application, including Kiosk Mode (Lock Task Mode) provisioning on the Samsung Tab A9.

## 1. Environment Setup
Ensure the `.env` file in the `child_app/` directory is correctly configured with your Supabase credentials:
```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

## 2. Build the Application
Generate the release APK:
```bash
cd child_app
flutter build apk --release
```
The APK will be located at:
`build/app/outputs/flutter-apk/app-release.apk`

## 3. Kiosk Mode Provisioning
To enable full **Device Owner** mode (disabling status bar, Home, and Recents buttons):

### Prerequisites
- Android SDK Platform-Tools (ADB) installed on your PC.
- USB Debugging enabled on the tablet.
- **IMPORTANT:** Remove ALL accounts (Google, Samsung, etc.) from the device in **Settings > Accounts**.

### Steps
1. Install the APK on the tablet.
2. Connect to your PC via USB.
3. Run the following ADB command:
   ```bash
   adb shell dpm set-device-owner com.autismassist.child_app/.MyDeviceAdminReceiver
   ```
4. If successful, you will see: `Success: Device owner set to package com.autismassist.child_app`

## 4. Pairing with Parent App
1. Launch Lumina Connect.
2. Long-press the "Lumina" title on the splash/home screen to enter the **Admin Gate**.
3. Enter the Admin PIN: `2468`.
4. Navigate to the **Pairing Screen**.
5. On the **Parent App**, go to **Add Child** to generate a Pairing QR Code.
6. Scan the QR code with the tablet to link the devices.

## 5. Maintenance & Updates
- **Exit Kiosk Mode:** Long-press the app title and enter PIN `2468` to access settings or exit the app.
- **Factory Reset:** If you need to remove Device Owner status, you must factory reset the device or use `adb shell dpm remove-active-admin`.

## Troubleshooting
- **"Already has accounts"**: Double-check that **Work Profiles** or hidden accounts are also removed.
- **"Not a device admin"**: Ensure the app is correctly installed and the package name matches `com.autismassist.child_app`.
