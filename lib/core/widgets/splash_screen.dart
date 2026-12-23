import 'package:raregister/l10n/languages.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_providers.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _radarRotation;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _pingScale;
  late final Animation<double> _pingOpacity;
  bool _minimumDelayFinished = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _radarRotation = Tween<double>(begin: -.8, end: math.pi * 1.7).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, .72, curve: Curves.easeInOutCubic),
      ),
    );
    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(.44, .76, curve: Curves.easeOut),
      ),
    );
    _logoScale = Tween<double>(begin: .78, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(.44, .84, curve: Curves.easeOutBack),
      ),
    );
    _pingScale = Tween<double>(begin: .2, end: 2.25).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(.58, .92, curve: Curves.easeOut),
      ),
    );
    _pingOpacity = Tween<double>(begin: .8, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(.58, .92, curve: Curves.easeOut),
      ),
    );

    _controller.forward();

    Future<void>.delayed(const Duration(milliseconds: 2450), () {
      if (!mounted) return;
      _minimumDelayFinished = true;
      _navigateWhenReady(ref.read(authSessionProvider));
    });
  }

  void _navigateWhenReady(AsyncValue<AuthSessionSnapshot> authSession) {
    if (!_minimumDelayFinished || _navigated || authSession.isLoading) return;
    _navigated = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final from = GoRouterState.of(context).uri.queryParameters['from'];
      final signedIn = authSession.valueOrNull?.isSignedIn ??
          SupabaseService.client.auth.currentSession != null;

      if (!SupabaseService.isConfigured) {
        context.go('/config');
      } else if (signedIn) {
        context.go(_safeSignedInDestination(from));
      } else if (from != null && from.isNotEmpty) {
        context.go('/login?from=${Uri.encodeComponent(from)}');
      } else {
        context.go('/onboarding');
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  String _safeSignedInDestination(String? from) {
    if (from == null || from.isEmpty) return '/feed';
    final uri = Uri.tryParse(from);
    final path = uri?.path;
    if (path == null ||
        {
          '/splash',
          '/config',
          '/onboarding',
          '/login',
          '/register',
          '/forgot-password',
          '/login-callback',
        }.contains(path)) {
      return '/feed';
    }
    return from;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authSession = ref.watch(authSessionProvider);
    ref.listen(authSessionProvider, (_, next) => _navigateWhenReady(next));
    _navigateWhenReady(authSession);

    return Scaffold(
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 320,
                  height: 320,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(292, 292),
                        painter: _RadarPainter(
                          rotation: _radarRotation.value,
                          progress: _controller.value,
                          color: AppTheme.neon,
                        ),
                      ),
                      Opacity(
                        opacity: _pingOpacity.value,
                        child: Transform.scale(
                          scale: _pingScale.value,
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.neon,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      FadeTransition(
                        opacity: _logoOpacity,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(42),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.neon.withValues(alpha: .2),
                                  blurRadius: 64,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(42),
                              child: Image.asset(
                                'assets/branding/logo-png.png',
                                width: 228,
                                height: 228,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.speed_rounded,
                                  size: 92,
                                  color: AppTheme.neon,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'RareGister',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                Text(context.l10n.tagline),
                const SizedBox(height: 22),
                const SizedBox(
                  width: 92,
                  child: LinearProgressIndicator(minHeight: 3),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  const _RadarPainter({
    required this.rotation,
    required this.progress,
    required this.color,
  });

  final double rotation;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final gridPaint = Paint()
      ..color = color.withValues(alpha: .13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas
      ..drawCircle(center, radius * .95, gridPaint)
      ..drawCircle(center, radius * .66, gridPaint)
      ..drawCircle(center, radius * .36, gridPaint)
      ..drawLine(
        Offset(center.dx - radius * .95, center.dy),
        Offset(center.dx + radius * .95, center.dy),
        gridPaint,
      )
      ..drawLine(
        Offset(center.dx, center.dy - radius * .95),
        Offset(center.dx, center.dy + radius * .95),
        gridPaint,
      );

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(rotation);

    final sweepPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi / 2.4,
        colors: [
          color.withValues(alpha: 0),
          color.withValues(alpha: .08),
          color.withValues(alpha: .42),
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius));

    final path = Path()
      ..moveTo(0, 0)
      ..arcTo(
        Rect.fromCircle(center: Offset.zero, radius: radius * .92),
        0,
        math.pi / 2.4,
        false,
      )
      ..close();

    canvas.drawPath(path, sweepPaint);

    final linePaint = Paint()
      ..color = color.withValues(alpha: .95)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas
      ..drawLine(Offset.zero, Offset(radius * .92, 0), linePaint)
      ..restore();

    if (progress > .5) {
      final dotOpacity = ((progress - .5) * 2).clamp(0.0, 1.0);
      final dotPaint = Paint()..color = color.withValues(alpha: dotOpacity);
      canvas.drawCircle(
        Offset(center.dx + radius * .4, center.dy - radius * .25),
        4,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.rotation != rotation ||
        oldDelegate.progress != progress ||
        oldDelegate.color != color;
  }
}
