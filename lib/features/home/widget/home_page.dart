import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hiddify/core/router/bottom_sheets/bottom_sheets_notifier.dart';
import 'package:hiddify/features/home/widget/connection_button.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/features/profile/widget/profile_tile.dart';
import 'package:hiddify/features/proxy/active/active_proxy_card.dart';
import 'package:hiddify/features/proxy/active/active_proxy_delay_indicator.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  static const Color _navy = Color(0xFF1B3668);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeProfile = ref.watch(activeProfileProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ── Ambient background ───────────────────────────────
          _AmbientBackground(isDark: isDark),

          // ── Content ─────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    children: [
                      // Logo badge
                      _GlassContainer(
                        width: 40,
                        height: 40,
                        borderRadius: 13,
                        isDark: isDark,
                        child: Center(
                          child: Text(
                            'R',
                            style: TextStyle(
                              color: isDark ? Colors.white : _navy,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                        ),
                      ),
                      const Gap(12),
                      Text(
                        'RodinaVPN',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.8,
                          color: isDark ? Colors.white : _navy,
                        ),
                      ),
                      const Spacer(),
                      _GlassIconButton(
                        icon: Icons.tune_rounded,
                        isDark: isDark,
                        tooltip: 'Настройки',
                        onTap: () => ref
                            .read(bottomSheetsNotifierProvider.notifier)
                            .showQuickSettings(),
                      ),
                      const Gap(10),
                      _GlassIconButton(
                        icon: Icons.add_rounded,
                        isDark: isDark,
                        accent: true,
                        tooltip: 'Добавить подписку',
                        onTap: () => ref
                            .read(bottomSheetsNotifierProvider.notifier)
                            .showAddProfile(),
                      ),
                    ],
                  ),
                ),

                // Profile card
                switch (activeProfile) {
                  AsyncData(value: final profile?) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: _GlassCard(
                        isDark: isDark,
                        child: ProfileTile(
                          profile: profile,
                          isMain: true,
                          margin: EdgeInsets.zero,
                          color: Colors.transparent,
                        ),
                      ),
                    ),
                  _ => const SizedBox.shrink(),
                },

                // Connection area
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ConnectionButton(),
                        const Gap(20),
                        const ActiveProxyDelayIndicator(),
                      ],
                    ),
                  ),
                ),

                // Server card
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: _GlassCard(
                    isDark: isDark,
                    child: const ActiveProxyFooter(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Ambient background with color blobs ─────────────────────────
class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF080D1A), Color(0xFF0D1628), Color(0xFF111827)]
              : const [Color(0xFFF0F4FF), Color(0xFFF8F9FA), Color(0xFFEEF2FF)],
        ),
      ),
      child: Stack(
        children: [
          // Navy blob top-left
          Positioned(
            top: -80,
            left: -60,
            child: _Blob(
              size: 300,
              color: isDark
                  ? const Color(0xFF1B3668).withValues(alpha: .5)
                  : const Color(0xFF1B3668).withValues(alpha: .08),
            ),
          ),
          // Orange blob bottom-right
          Positioned(
            bottom: 80,
            right: -60,
            child: _Blob(
              size: 260,
              color: isDark
                  ? const Color(0xFFF5820D).withValues(alpha: .25)
                  : const Color(0xFFF5820D).withValues(alpha: .12),
            ),
          ),
          // Secondary navy blob center
          Positioned(
            top: MediaQuery.of(context).size.height * 0.35,
            left: MediaQuery.of(context).size.width * 0.1,
            child: _Blob(
              size: 200,
              color: isDark
                  ? const Color(0xFF2A4F9A).withValues(alpha: .3)
                  : const Color(0xFF2A4F9A).withValues(alpha: .06),
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
        child: const SizedBox.expand(),
      ),
    );
  }
}

// ── Glass card ──────────────────────────────────────────────────
class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.isDark, required this.child});
  final bool isDark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isDark
                ? Colors.white.withValues(alpha: .07)
                : Colors.white.withValues(alpha: .65),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: .12)
                  : Colors.white.withValues(alpha: .9),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ── Glass container ─────────────────────────────────────────────
class _GlassContainer extends StatelessWidget {
  const _GlassContainer({
    required this.isDark,
    required this.child,
    this.width,
    this.height,
    this.borderRadius = 16,
  });
  final bool isDark;
  final Widget child;
  final double? width;
  final double? height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            color: isDark
                ? Colors.white.withValues(alpha: .1)
                : Colors.white.withValues(alpha: .6),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: .15)
                  : Colors.white.withValues(alpha: .8),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ── Glass icon button ────────────────────────────────────────────
class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.isDark,
    required this.onTap,
    required this.tooltip,
    this.accent = false,
  });
  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;
  final String tooltip;
  final bool accent;

  static const Color _orange = Color(0xFFF5820D);
  static const Color _navy = Color(0xFF1B3668);

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: accent
                  ? _orange.withValues(alpha: .2)
                  : (isDark
                      ? Colors.white.withValues(alpha: .1)
                      : Colors.white.withValues(alpha: .6)),
              border: Border.all(
                color: accent
                    ? _orange.withValues(alpha: .4)
                    : (isDark
                        ? Colors.white.withValues(alpha: .15)
                        : Colors.white.withValues(alpha: .8)),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: accent
                  ? _orange
                  : (isDark
                      ? Colors.white.withValues(alpha: .85)
                      : _navy.withValues(alpha: .7)),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
