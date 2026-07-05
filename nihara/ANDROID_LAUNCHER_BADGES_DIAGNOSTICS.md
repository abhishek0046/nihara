# 📱 ANDROID LAUNCHER BADGES & ICON DOT DIAGNOSTICS
**Date: May 30, 2026**

If your in-app "i" badges work perfectly but the native red dot/number does not appear on your Android phone's home screen launcher icon, this is due to a classic **Android OS architecture limitation**. 

Here is the explanation of why this happens and how to configure your phone settings to enable it immediately.

---

## 🏛️ 1. Why Android Launcher Badges are Unique
Unlike iOS, which has a single, standardized system-wide API for app icon badges, **Android does not have a unified system API for launcher badges.** 

Instead:
1. **Manufacturer Customization**: Each manufacturer (Samsung, Xiaomi, OnePlus, Google Pixel, Oppo, etc.) builds its own custom home screen "Launcher" app (OneUI, OxygenOS, Pixel Launcher, etc.). 
2. **Custom Badging APIs**: Older badging libraries like `flutter_app_badger` communicate with the launcher using custom proprietary APIs (e.g. telling Samsung's launcher or Xiaomi's launcher directly). If your phone's launcher blocks these background requests or isn't supported natively, the badge won't draw.
3. **The "Notification Tray" Rule (Stock Android & Pixel)**: 
   On stock Android (like Google Pixel, Motorola, or certain emulators), the launcher icon badge is a **"Notification Dot"**. The operating system will *only* draw the dot on the app icon if there is an **active notification currently sitting in your phone's top status bar tray**. Once the notification is dismissed or cleared, the dot disappears immediately!

---

## 🛠️ 2. How to Enable Badges in Your Android Phone Settings

Many Android devices disable app icon badges by default for third-party apps built outside the Google Play Store. Verify these settings on your phone:

### 📱 For Samsung Devices (One UI):
1. Go to **Settings** ➔ **Home Screen**.
2. Scroll down to **App icon badges** and make sure it is turned **ON**.
3. Tap **App icon badges** and select **Number** (to show unread counts) or **Dot** (to show a simple red dot).
4. Make sure **"Notifications on app icons"** is turned **ON** so they sync with incoming alerts.

### 📱 For Google Pixel & Motorola (Stock Android):
1. Go to **Settings** ➔ **Apps & Notifications** (or **Notifications**).
2. Tap **Advanced** ➔ **Allow notification dots**. Make sure this is turned **ON**.
3. Go back to your home screen, long-press the **NIHARA** app icon, tap the **Info (i)** button, select **Notifications**, and ensure **"Allow notification dot"** is enabled specifically for this app.

### 📱 For OnePlus & Realme (OxygenOS/RealmeUI):
1. Go to **Settings** ➔ **Notification & Status Bar** ➔ **Badges**.
2. Select **Number or Dot** or **Dot**. Make sure it is active.

---

## 🚀 3. The Production-Grade Solution: Local Notifications
For a production app published to the Google Play Store, we guarantee 100% badging reliability across *all* Android devices by posting a **Local System Notification** to the phone's top notification tray whenever a message arrives in the background.

When the app posts a notification to the system tray (using `flutter_local_notifications` or **Firebase Cloud Messaging - FCM**), the Android OS catches the notification and automatically draws the red dot/numbers on your home screen icon, ensuring complete compliance with Google's native design specs!
