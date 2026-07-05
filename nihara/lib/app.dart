import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_app_badger/flutter_app_badger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/services/chat_service.dart';

/// Root application widget.
class NiharaApp extends ConsumerStatefulWidget {
  const NiharaApp({super.key});

  @override
  ConsumerState<NiharaApp> createState() => _NiharaAppState();
}

class _NiharaAppState extends ConsumerState<NiharaApp> {
  StreamSubscription? _authSub;
  StreamSubscription? _badgeSub;

  @override
  void initState() {
    super.initState();
    _setupBadgeListener();

    // Listen to authentication changes (login/logout) to dynamically activate/deactivate the badge stream!
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      _setupBadgeListener();
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _badgeSub?.cancel();
    super.dispose();
  }

  void _setupBadgeListener() {
    _badgeSub?.cancel();

    final myId = Supabase.instance.client.auth.currentUser?.id;
    if (myId == null) {
      // Clear launcher badge if logged out
      FlutterAppBadger.isAppBadgeSupported().then((supported) {
        if (supported) FlutterAppBadger.removeBadge();
      });
      return;
    }

    // Connect real-time WebSocket unread stream to native launcher icon badge count
    _badgeSub = ChatService.streamTotalUnreadCount().listen((count) {
      FlutterAppBadger.isAppBadgeSupported().then((supported) {
        if (supported) {
          if (count > 0) {
            FlutterAppBadger.updateBadgeCount(count);
          } else {
            FlutterAppBadger.removeBadge();
          }
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    // Dynamically set native macOS window title from Dart at runtime!
    WidgetsBinding.instance.addPostFrameCallback((_) {
      const MethodChannel('com.example.nihara/window')
          .invokeMethod('setWindowTitle', AppConfig.brandName)
          .catchError((_) {}); // Safely ignore on other platforms (iOS/Android)
    });

    return MaterialApp.router(
      title: AppConfig.brandName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
