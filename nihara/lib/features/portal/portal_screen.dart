import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../config/app_config.dart';

/// A premium, glassmorphic gateway screen that routes users to 
/// either the shopping (Couture) or social (Connect) spaces.
class PortalScreen extends StatelessWidget {
  const PortalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── 1. Animated Ambient Background Gradient ────────────────
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFF0F0B0C), // Deep premium dark background
            ),
          ),
          
          // Glowing Ambient Orbs (Bottom Left & Top Right)
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.blushRose.withValues(alpha: 0.18),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: const SizedBox.shrink(),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF9E8BDE).withValues(alpha: 0.15), // Indigo Glow
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
                child: const SizedBox.shrink(),
              ),
            ),
          ),

          // ── 2. The Foreground Content ──────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  
                  // Brand Header
                  Text(
                    AppConfig.brandName,
                    style: AppTypography.displayLarge.copyWith(
                      color: Colors.white,
                      fontSize: 36,
                      letterSpacing: 4,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'CHOOSE YOUR SPACE',
                    style: AppTypography.labelSmall.copyWith(
                      color: Colors.white60,
                      letterSpacing: 2.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  
                  const Spacer(),

                  // ── 3. The Two Universe Selector Cards ──────────────────
                  
                  // Card A: 🛍️ Nihara Couture (Shopping)
                  _PortalCard(
                    title: 'NIHRARA COUTURE',
                    subtitle: 'Women\'s Premium Fashion & Tailoring',
                    icon: Icons.shopping_bag_outlined,
                    accentColor: AppColors.blushRose,
                    onTap: () => context.push('/home'),
                  ),
                  
                  const SizedBox(height: AppSpacing.lg),
                  
                  // Card B: 💬 Nihara Connect (Chats)
                  _PortalCard(
                    title: 'NIHARA CONNECT',
                    subtitle: 'Real-Time Dynamic Secure Chat',
                    icon: Icons.chat_bubble_outline_rounded,
                    accentColor: const Color(0xFF9E8BDE), // Indigo
                    onTap: () => context.push('/chat'),
                  ),

                  const Spacer(),
                  
                  // Footer Copyright
                  const Text(
                    'Copyright © 2026 Nihara Tech. All rights reserved.',
                    style: TextStyle(color: Colors.white24, fontSize: 10),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 🎁 PREMIUM GLASSMORPHIC CARD WIDGET ────────────────────────────

class _PortalCard extends StatefulWidget {
  const _PortalCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  State<_PortalCard> createState() => _PortalCardState();
}

class _PortalCardState extends State<_PortalCard> with SingleTickerProviderStateMixin {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          transform: Matrix4.identity()..translate(0.0, _isHovered ? -6.0 : 0.0),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: _isHovered ? 0.08 : 0.04),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: _isHovered 
                  ? widget.accentColor.withValues(alpha: 0.4)
                  : Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered 
                    ? widget.accentColor.withValues(alpha: 0.15)
                    : Colors.transparent,
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon Box with circular accent boundary
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: widget.accentColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.icon,
                  color: widget.accentColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              
              // Text Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: AppTypography.headingSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Chevron Right Indicator
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white30,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
