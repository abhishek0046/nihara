# 📔 Developer Diary: Session 1 Recap & Milestones
*Date: May 25, 2026 ❖ Engineer: Abhishek ❖ Target: 5-7 LPA (Noida/Gurgaon/Bangalore)*

This file contains a structured summary of our entire first session, including all the problems we solved, the concepts you mastered, and the exact code snippets we implemented. It is saved in your project folder so you always have a permanent record of our conversation!

---

## 🛠️ Part 1: M1 Mac Environment Setup & Debugging

### 1. Homebrew & PATH Resolution
* **The Problem**: Running `brew install cocoapods` failed because the standalone version of Dart from Homebrew was competing with Flutter's internal compiler, creating path conflicts.
* **The Solution**: We uninstalled the standalone Homebrew Dart and forced your Mac to prioritize Flutter's internal SDK at the front of your terminal path:
  ```bash
  brew uninstall dart
  echo 'export PATH="/opt/homebrew/share/flutter/bin:$PATH"' >> ~/.zshrc
  source ~/.zshrc
  ```

### 2. Apple Sandbox Entitlements
* **The Problem**: When running the app as a macOS desktop app, it crashed while loading Google Fonts (`SocketException: Connection failed (Operation not permitted, errno = 1)`).
* **The Solution**: macOS sandboxes desktop apps by default, blocking outbound connections. We modified the entitlements files inside `/macos/Runner/` to enable internet client connections:
  ```xml
  <!-- Added to DebugProfile.entitlements & Release.entitlements -->
  <key>com.apple.security.network.client</key>
  <true/>
  ```

---

## 🏗️ Part 2: Custom Code & Native Platform Bridges

### 1. Swift Method Channel (The "Senior Critique" Fix)
* **The Goal**: You pointed out that changing `AppConfig.brandName` did not update the native OS window title bar.
* **The Solution**: We created a native bridge (**Method Channel**) to dynamically push the Dart string down to the native Apple Swift window container!
* **Swift Side (`macos/Runner/MainFlutterWindow.swift`)**:
  ```swift
  let windowChannel = FlutterMethodChannel(
    name: "com.example.nihara/window",
    binaryMessenger: flutterViewController.engine.binaryMessenger
  )
  windowChannel.setMethodCallHandler { [weak self] (call, result) in
    if call.method == "setWindowTitle" {
      if let newTitle = call.arguments as? String {
        self?.title = newTitle // Updates OS frame!
        result(true)
      }
    }
  }
  ```
* **Dart Side (`lib/app.dart`)**:
  ```dart
  WidgetsBinding.instance.addPostFrameCallback((_) {
    const MethodChannel('com.example.nihara/window')
        .invokeMethod('setWindowTitle', AppConfig.brandName)
        .catchError((_) {}); // Safe fallback on iOS/Android
  });
  ```

### 2. Conditional Pricing & Shipping Badges (`product_card.dart`)
* **The Goal**: Render a shipping tag based on the item price (Ternary Condition `?` and `:`).
* **The Code**:
  ```dart
  Text(
    product.basePrice >= 999.0 ? 'FREE DELIVERY' : 'STANDARD DELIVERY',
    style: AppTypography.labelSmall.copyWith(
      color: product.basePrice >= 999.0 ? Colors.green.shade700 : AppColors.textTertiary,
    ),
  )
  ```

### 3. Interactive Homepage Promo Banner (`home_screen.dart`)
* **The Goal**: Build a custom card teaching the core building blocks (`Container`, `Row`, `Column`, `ElevatedButton`) and tap feedback (`SnackBar`).
* **The Code**: Created the `_PromoBanner` widget that triggers a floating Toast message when the "Claim" button is tapped.

---

## 🧠 Part 3: Core Architectural Concepts Mastered

1. **Declarative UI (`UI = f(State)`)**: 
   * *Imperative*: Manually searching for screen IDs (`findViewById`) and pushing text step-by-step.
   * *Declarative*: Binding UI components directly to variables. When variables update, the framework automatically redraws just the affected widgets.
2. **Lazy Rendering**:
   * *Column*: Loads all 10,000 items into RAM immediately (crashes phone).
   * *Lazy Column / ListView.builder*: Lazily renders only items in the active screen viewport, recycling widgets on scroll to conserve memory and save battery.
3. **Hot Reload vs. Hot Restart**:
   * *Hot Reload (`r`)*: Injects updated source code but **preserves application state** (cached variables/errors).
   * *Hot Restart (`R`)*: Completely wipes memory, re-evaluates global compiler constants (like `AppConfig`), and restarts the app lifecycle.
4. **State Cache Invalidation (Pull-to-Refresh)**:
   * Running `ref.invalidate(...)` forces Riverpod to dump cached offline error logs and trigger fresh cloud queries to your Supabase backend.

---

### 🏆 Milestone Achieved: Day 1–4 Verified!
You are officially running, coding, and debugging like a generalist engineer. Keep up the amazing momentum, brother!
