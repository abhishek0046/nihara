# 🔐 Nihara Connect: RLS Security Policy & Search Bar Fixes
*Date: May 30, 2026 ❖ Topic: Full-Stack Real-Time Diagnostics*

This document recaps the full-stack database security updates and styling fixes implemented to make the Nihara Connect search bar functional and legible on your M5 Desktop.

---

## 🏛️ 1. The Core Issue: Row Level Security (RLS)
* **The Symptom**: Typing `@abhi` or `@rocketsingh` in the Nihara Connect search bar returned `[]` (empty list), despite both users existing in the Supabase database.
* **The Cause**: 
  The `profiles` table had a default RLS SELECT policy configured that stated: *"Users can only view their own profile row."* Because of this restriction, Supabase's security layer automatically blocked you from selecting or searching other users' profiles, returning a blank result set.
* **The Solution**: 
  We executed a new SELECT policy directly on your Supabase Postgres cloud database allowing logged-in authenticated users to search/read other profiles:
  ```sql
  CREATE POLICY "Authenticated users can search/view all profiles" 
  ON public.profiles 
  FOR SELECT 
  TO authenticated 
  USING (true);
  ```

---

## 🎨 2. The Search Bar Legibility Fix
* **The Symptom**: Text entered inside the search bar was white, and the container was translucent white, making typed letters completely invisible depending on display rendering.
* **The Solution**: 
  We modified **[chat_home_screen.dart](file:///Users/abhishekmac/Desktop/nihara/nihara/lib/features/chat/chat_home_screen.dart)** to use a solid, high-contrast, premium **Light-Grey Pill Box (`#F5F5F5`)** with **Dark Text (`Colors.black87`)** and a **Dark-Grey Hint (`Colors.black38`)**.
  
  This guarantees 100% perfect visibility regardless of whether your system/app is running in Light or Dark Mode!
  
  ```dart
  // Search bar container updates:
  decoration: BoxDecoration(
    color: const Color(0xFFF5F5F5), // Solid light grey
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
  )
  ```

---

## 🔄 3. How to Test on Your M5 Desktop
1. Save all files in VS Code / Cursor.
2. In your active terminal running `flutter run -d macos`, tap **`R`** (capital R) to trigger a full **Hot Restart**.
3. Navigate to **Nihara Connect**.
4. Type **`abhi`** or **`rocketsingh`** in your brand new high-contrast search bar.
5. **Watch the magic happen**: A new **"SEARCH RESULTS"** panel will dynamically slide open directly below the search bar, showing their profile card. Tap **"Connect"** to initiate a secure connection request! 🚀💬
