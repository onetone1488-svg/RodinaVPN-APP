import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/core/router/bottom_sheets/bottom_sheets_notifier.dart';
import 'package:hiddify/core/router/dialog/dialog_notifier.dart';
import 'package:hiddify/features/connection/model/connection_status.dart';
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/features/settings/notifier/config_option/config_option_notifier.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ConnectionButton extends HookConsumerWidget {
  const ConnectionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationsProvider).requireValue;
    final connectionStatus = ref.watch(connectionNotifierProvider);
    final requiresReconnect =
        ref.watch(configOptionNotifierProvider).valueOrNull;

    final isConnected = connectionStatus.value == const Connected();
    final isConnecting = connectionStatus is AsyncLoading;

    final label = switch (connectionStatus) {
      AsyncData(value: Connected()) when requiresReconnect == true =>
        t.connection.reconnect,
      AsyncData(value: Connected()) => t.connection.connected,
      AsyncLoading() => t.connection.connecting,
      AsyncData(value: _) => t.connection.connect,
      _ => t.connection.connect,
    };

    final onTap = switch (connectionStatus) {
      AsyncData(value: Connected()) when requiresReconnect == true =>
        () async {
          final p = await ref.read(activeProfileProvider.future);
          await ref.read(connectionNotifierProvider.notifier).reconnect(p);
        },
      AsyncData(value: Disconnected()) || AsyncError() => () async {
          if (ref.read(activeProfileProvider).valueOrNull == null) {
            await ref
                .read(dialogNotifierProvider.notifier)
                .showNoActiveProfile();
            ref
                .read(bottomSheetsNotifierProvider.notifier)
                .showAddProfile();
            return;
          }
          if (await ref
              .read(dialogNotifierProvider.notifier)
              .showExperimentalFeatureNotice()) {
            await ref
                .read(connectionNotifierProvider.notifier)
                .toggleConnection();
          }
        },
      AsyncData(value: Connected()) => () async {
          await ref
              .read(connectionNotifierProvider.notifier)
              .toggleConnection();
        },
      _ => () {},
    };

    return _LiquidGlassButton(
      isConnected: isConnected,
      isConnecting: isConnecting,
      label: label,
      onTap: onTap,
    );
  }
}

class _LiquidGlassButton extends StatefulWidget {
  const _LiquidGlassButton({
    required this.isConnected,
    required this.isConnecting,
    required this.label,
    required this.onTap,
  });

  final bool isConnected;
  final bool isConnecting;
  final String label;
  final VoidCallback onTap;

  @override
  State<_LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<_LiquidGlassButton>
    with TickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final AnimationController _rotateCtrl;
  late final AnimationController _pressCtrl;
  late final AnimationController _stateCtrl;

  late final Animation<double> _pulse;
  late final Animation<double> _press;
  late final Animation<double> _stateProgress;

  static const _navy = Color(0xFF1B3668);
  static const _navyDeep = Color(0xFF0D1E3E);
  static const _orange = Color(0xFFF5820D);
  static const _orangeDeep = Color(0xFFD4630A);

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _rotateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    _stateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _pulse = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _press = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut),
    );

    _stateProgress = CurvedAnimation(
      parent: _stateCtrl,
      curve: Curves.easeInOutCubic,
    );

    if (widget.isConnected) _stateCtrl.value = 1.0;
  }

  @override
  void didUpdateWidget(_LiquidGlassButton old) {
    super.didUpdateWidget(old);
    if (widget.isConnecting != old.isConnecting) {
      if (widget.isConnecting) {
        _rotateCtrl.repeat();
      } else {
        _rotateCtrl.stop();
        _rotateCtrl.reset();
      }
    }
    if (widget.isConnected != old.isConnected) {
      if (widget.isConnected) {
        _stateCtrl.forward();
      } else {
        _stateCtrl.reverse();
      }
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _rotateCtrl.dispose();
    _pressCtrl.dispose();
    _stateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTapDown: (_) => _pressCtrl.forward(),
          onTapUp: (_) {
            _pressCtrl.reverse();
            widget.onTap();
          },
          onTapCancel: () => _pressCtrl.reverse(),
          child: AnimatedBuilder(
            animation: Listenable.merge(
                [_pulse, _press, _stateProgress, _rotateCtrl]),
            builder: (context, _) {
              final t = _stateProgress.value;
              final primaryColor = Color.lerp(_navy, _orange, t)!;
              final deepColor = Color.lerp(_navyDeep, _orangeDeep, t)!;
              final glowOpacity = isDark ? 0.6 : 0.35;

              return Transform.scale(
                scale: _press.value,
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer glow blob
                      Transform.scale(
                        scale: _pulse.value,
                        child: Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor
                                    .withValues(alpha: glowOpacity * 0.5),
                                blurRadius: 60,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Outermost glass ring
                      ClipOval(
                        child: BackdropFilter(
                          filter:
                              ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: primaryColor
                                  .withValues(alpha: isDark ? 0.08 : 0.06),
                              border: Border.all(
                                color: primaryColor.withValues(alpha: 0.25),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Connecting arc spinner
                      if (widget.isConnecting)
                        Transform.rotate(
                          angle: _rotateCtrl.value * 2 * math.pi,
                          child: CustomPaint(
                            size: const Size(200, 200),
                            painter: _SpinnerPainter(color: primaryColor),
                          ),
                        ),

                      // Middle glass ring
                      ClipOval(
                        child: BackdropFilter(
                          filter:
                              ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: Container(
                            width: 166,
                            height: 166,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: primaryColor
                                  .withValues(alpha: isDark ? 0.12 : 0.08),
                              border: Border.all(
                                color: Colors.white
                                    .withValues(alpha: isDark ? 0.15 : 0.6),
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Core button — solid gradient
                      Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Color.lerp(
                                  primaryColor.withValues(alpha: 0.9),
                                  primaryColor,
                                  0.5)!,
                              deepColor,
                            ],
                            center: const Alignment(-0.3, -0.3),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor
                                  .withValues(alpha: glowOpacity),
                              blurRadius: 30,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: primaryColor
                                  .withValues(alpha: glowOpacity * 0.4),
                              blurRadius: 60,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 350),
                            transitionBuilder: (child, anim) =>
                                ScaleTransition(
                              scale: anim,
                              child: FadeTransition(
                                  opacity: anim, child: child),
                            ),
                            child: Icon(
                              key: ValueKey(widget.isConnected),
                              widget.isConnected
                                  ? Icons.shield_rounded
                                  : Icons.power_settings_new_rounded,
                              color: Colors.white,
                              size: 44,
                              shadows: const [
                                Shadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Specular highlight (top-left shine)
                      Positioned(
                        top: 38,
                        left: 48,
                        child: Container(
                          width: 32,
                          height: 12,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 28),

        // Status label with animated slide
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.4),
                end: Offset.zero,
              ).animate(
                  CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
              child: child,
            ),
          ),
          child: Text(
            key: ValueKey(widget.label),
            widget.label,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.3,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.9)
                  : const Color(0xFF1B3668).withValues(alpha: 0.85),
            ),
          ),
        ),
      ],
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = SweepGradient(
        colors: [color.withValues(alpha: 0), color],
        startAngle: 0,
        endAngle: math.pi * 1.6,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
      0,
      math.pi * 1.6,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => old.color != color;
}
