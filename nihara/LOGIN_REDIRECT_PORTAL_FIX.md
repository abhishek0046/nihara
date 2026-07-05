# 🛠️ NIHARA AUTH: LOGIN REDIRECT TO PORTAL GATEWAY FIX
**Date: May 30, 2026**

Today we resolved a flow inconsistency where logging in for the first time redirected the user directly to the shopping experience (`/home`) instead of the central **Choose Your Space** portal selection page (`/portal`).

---

## 🚨 The Symptom
* **First-Time Login**: After launching the app, entering credentials, and tapping **SIGN IN**, the app routed the user directly to Nihara Couture (the shopping screen, `/home`), bypassing the choosing gateway.
* **App Restart**: If the user was already authenticated and restarted the app, the splash loader routed them directly to `/portal` (the choosing gateway page), as expected.

---

## 💡 The Root Cause
In **`login_screen.dart`**, the callback for successful credentials verification had an absolute path route pointing directly to the storefront:
```dart
// Location: lib/features/auth/screens/login_screen.dart
context.go('/home');
```

Meanwhile, GoRouter's global middleware redirect logic was correctly configured to route authenticated sessions hitting any `/login` or auth-related paths to the choosing portal:
```dart
// Location: lib/core/router/app_router.dart
if (isLoggedIn && isAuthRoute) {
  return '/portal';
}
```

This created a mismatch: first-time logins bypassed the router middleware checks because the screen forced a direct transition to `/home`. Restarts, however, initiated from `/splash` and checked auth states, leading to a correct redirect to `/portal`.

---

## 🛠️ The Fix Implemented

We aligned the paths to ensure the user is always presented with the central universe choice gateway:

### 1️⃣ Updated Login Screen Redirection (`lib/features/auth/screens/login_screen.dart`)
We changed the navigation path to go to `/portal` upon successful login:

```dart
// Location: lib/features/auth/screens/login_screen.dart
// Updated:
context.go('/portal');
```

Now, regardless of whether a user logs in for the first time or returns after a fresh application relaunch, they will be greeted by the stunning glassmorphic Portal Screen to choose between Nihara Couture (Fashion & Tailoring) or Nihara Connect (WebSocket Real-Time Chat)!

---

## 🔄 How to Verify & Launch:
1. Save all files.
2. If already logged in, log out to return to the Sign In screen.
3. Enter your login credentials and tap **SIGN IN**.
4. **The app will now seamlessly transition directly to the beautiful Portal gateway screen!** 🚀💬
