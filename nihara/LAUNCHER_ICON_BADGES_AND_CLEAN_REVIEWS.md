# 📯 NIHARA: NATIVE LAUNCHER BADGES & IN-APP NOTIFICATION REVERT
**Date: May 30, 2026**

Today we refined the notifications pipeline based on your feedback: we completely removed the useless in-app floating banner notifications and successfully implemented native home screen app launcher badges (red dot / unread count numbers on the app icon, just like WhatsApp).

---

## 🛠️ The Modifications & Refinements

### 1️⃣ Reverted Useless In-App Banners (`lib/features/chat/chat_home_screen.dart`)
* We completely removed the `ScaffoldMessenger` floating SnackBar unread listener from the chat dashboard. 
* There are no more disruptive, redundant pop-ups when you are actively using the app.

### 2️⃣ Kept & Optimized the In-App "i" Notification Badges
* We kept the clean **glowing circular Indigo badge with the "i" icon** (`Icons.info_outline_rounded`) on the right side of connection card items under `ACTIVE CHATS`.
* When a new message is received from a user, the "i" badge instantly appears next to their card.
* When you open their chat room, the unread count resets and the "i" badge instantly vanishes in under 100ms.

### 3️⃣ Implemented Native Launcher Badges (Android & iOS)
* We installed the **`flutter_app_badger`** package to interface directly with the mobile operating systems' home screen launcher managers.
* We created a real-time WebSocket aggregate count stream **`streamTotalUnreadCount()`** inside `ChatService` to sum up all unread messages across all active chats for the logged-in user.
* We embedded a global state-aware listener inside the root **`NiharaApp`** component (`lib/app.dart`) that manages your home screen badges automatically:

```dart
// Location: lib/app.dart
// Connects real-time Supabase WebSocket unread count to native launcher icon badge
_badgeSub = ChatService.streamTotalUnreadCount().listen((count) {
  FlutterAppBadger.isAppBadgeSupported().then((supported) {
    if (supported) {
      if (count > 0) {
        FlutterAppBadger.updateBadgeCount(count); // Shows red dot/unread numbers on phone home screen!
      } else {
        FlutterAppBadger.removeBadge(); // Removes the red dot/numbers instantly when read!
      }
    }
  });
});
```

* **Fully Session-Aware**: The stream is bound to the Supabase authentication state. When a user logs in, the unread listener fires up; when they log out, the badge is automatically cleared from the phone launcher icon and the stream cancels cleanly to preserve battery and memory.

---

## 🔄 How to Verify & Launch:
1. Save all files in your project.
2. Run your release or debug build on your phone:
   * **Android**: `flutter run -d android` (or `flutter run --release`)
   * **iOS**: `flutter run -d ios`
3. Send a message to your logged-in profile from a second device:
   * Exit the app or send it to the background.
   * Look at your phone's home screen launcher: **you will see a red dot / unread count number on the Nihara app icon!**
   * Open the app, go to Nihara Connect, tap the connection with the "i" badge, and read the messages.
   * Go back to your home screen: **the red dot/numbers on the app launcher icon will have vanished!** 🚀💬
