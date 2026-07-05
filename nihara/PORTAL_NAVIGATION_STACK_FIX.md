# 🛠️ NIHARA PORTAL: GATEWAY STACK PRESERVATION & BACK NAVIGATION FIX
**Date: May 30, 2026**

Today we resolved a navigation flow mismatch between the main gateway choosing page (Portal Screen) and the child universes (Nihara Couture & Nihara Connect).

---

## 🚨 The Symptom
While inside the Active Chats dashboard (`/chat`) or the e-commerce shopping homepage (`/home`), pressing the physical hardware back button (or performing a back swipe gesture) on Android/iOS closed the app entirely instead of returning to the central **Choose Your Space** portal selection gateway.

---

## 💡 The Root Cause
In **`portal_screen.dart`**, when the user tapped on the selector cards for **Nihara Couture** or **Nihara Connect**, the app executed GoRouter's `context.go()` command:
```dart
onTap: () => context.go('/chat')
```
`context.go()` works by fully replacing the active navigation path. Since the Portal gateway route (`/portal`) was discarded and replaced in the backstack, the child screen became the lone root of the Navigator stack. When the user requested to go "back," Flutter had no history left to pop and was forced to close the application.

---

## 🛠️ The Fix Implemented

We resolved this by preserving the Gateway in the history stack, enabling perfect fluid navigation:

### 1️⃣ Updated Portal Navigation (`lib/features/portal/portal_screen.dart`)
We updated the universe selector handlers to use **`context.push`** instead of `context.go`. This keeps the premium glassmorphic gateway screen loaded directly underneath the respective child space, ready to pop back instantly:

```dart
// Location: lib/features/portal/portal_screen.dart

// Card A: 🛍️ Nihara Couture (Shopping)
onTap: () => context.push('/home')

// Card B: 💬 Nihara Connect (Chats)
onTap: () => context.push('/chat')
```

### 2️⃣ Safe AppBar Back Navigation (`lib/features/chat/chat_home_screen.dart`)
We updated the grid icon leading button inside the `ChatHomeScreen`'s AppBar to respect the new navigation structure, popping the stack safely if history exists and falling back to GoRouter's absolute pathing only if launched directly:

```dart
// Location: lib/features/chat/chat_home_screen.dart
leading: IconButton(
  icon: const Icon(Icons.grid_view_rounded, color: Colors.white70),
  onPressed: () {
    if (context.canPop()) {
      context.pop(); // Returns smoothly to /portal
    } else {
      context.go('/portal'); // Fallback structure
    }
  },
)
```

---

## 🔄 How to Verify & Launch:
1. Save all open project files in your editor.
2. Tap **`R`** (capital R) inside your debugging terminal to execute a Hot Restart.
3. Open your app and select either **Nihara Couture** or **Nihara Connect**.
4. Press the phone's hardware back button, perform a swipe-back gesture, or tap the grid AppBar button.
5. **The app will now slide you smoothly back to the central Portal choosing page!** 🚀💬
