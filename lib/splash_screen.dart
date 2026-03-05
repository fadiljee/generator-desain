import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'main.dart';

// ══════════════════════════════════════════════════════════
//  SPLASH SCREEN - TelkomAkses DOW Poster Generator
//  Tambahkan file ini ke project, lalu ubah `home:` di main.dart
//  dari `HomeScreen()` menjadi `SplashScreen()`
// ══════════════════════════════════════════════════════════

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  // ── Controllers ──────────────────────────────────────────
  late AnimationController _bgController;        // background gradient sweep
  late AnimationController _ringController;      // rotating ring
  late AnimationController _pulseController;     // pulsing glow
  late AnimationController _logoController;      // logo pop-in
  late AnimationController _textController;      // text slide-up
  late AnimationController _progressController;  // loading bar
  late AnimationController _exitController;      // exit fade-out

  // ── Animations ───────────────────────────────────────────
  late Animation<double> _bgAnim;
  late Animation<double> _ringAnim;
  late Animation<double> _pulseAnim;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _textOpacity;
  late Animation<double> _progressAnim;
  late Animation<double> _exitAnim;

  @override
  void initState() {
    super.initState();

    // Background gradient shift — slow, looping
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _bgAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _bgController, curve: Curves.easeInOut),
    );

    // Rotating decorative ring
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _ringAnim = Tween<double>(begin: 0, end: 2 * math.pi).animate(_ringController);

    // Pulse glow behind logo
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Logo scale bounce
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.18), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.18, end: 0.92), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.92, end: 1.0), weight: 25),
    ]).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOut));
    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0, 0.4, curve: Curves.easeIn),
      ),
    );

    // Text slide up
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.6),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic));
    _textOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );

    // Progress bar
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _progressAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    // Exit fade
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _exitAnim = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeInOut),
    );

    _runSequence();
  }

  Future<void> _runSequence() async {
    // 1. Logo pops in after short delay
    await Future.delayed(const Duration(milliseconds: 300));
    _logoController.forward();

    // 2. Text appears shortly after logo
    await Future.delayed(const Duration(milliseconds: 500));
    _textController.forward();

    // 3. Progress bar fills up
    await Future.delayed(const Duration(milliseconds: 200));
    _progressController.forward();

    // 4. Wait for progress to finish, then fade out
    await Future.delayed(const Duration(milliseconds: 2600));
    _exitController.forward();

    // 5. Navigate to HomeScreen
    await Future.delayed(const Duration(milliseconds: 550));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          // ✅ FIX: hapus 'const' karena HomeScreen bukan const widget
          pageBuilder: (_, __, ___) => HomeScreen(),
          transitionsBuilder: (_, anim, __, child) {
            return FadeTransition(opacity: anim, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    }
  }

  @override
  void dispose() {
    _bgController.dispose();
    _ringController.dispose();
    _pulseController.dispose();
    _logoController.dispose();
    _textController.dispose();
    _progressController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnimatedBuilder(
      animation: Listenable.merge([
        _bgAnim,
        _ringAnim,
        _pulseAnim,
        _logoController,
        _textController,
        _progressController,
        _exitController,
      ]),
      builder: (context, _) {
        return FadeTransition(
          opacity: _exitAnim,
          child: Scaffold(
            body: Stack(
              children: [
                // ── Animated background gradient ──────────────
                _AnimatedBackground(progress: _bgAnim.value),

                // ── Decorative geometric rings ─────────────────
                Center(
                  child: _SpinningRings(
                    angle: _ringAnim.value,
                    size: size.width * 0.72,
                  ),
                ),

                // ── Pulsing glow behind logo ───────────────────
                Center(
                  child: Transform.scale(
                    scale: _pulseAnim.value,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF3B30).withOpacity(0.35),
                            blurRadius: 60,
                            spreadRadius: 20,
                          ),
                          BoxShadow(
                            color: const Color(0xFFCC1010).withOpacity(0.2),
                            blurRadius: 100,
                            spreadRadius: 40,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Logo ───────────────────────────────────────
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo container
                      FadeTransition(
                        opacity: _logoOpacity,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.25),
                                  blurRadius: 30,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(22),
                              child: Image.asset(
                                'assets/logo.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ── App Name & Tagline ─────────────────────
                      SlideTransition(
                        position: _textSlide,
                        child: FadeTransition(
                          opacity: _textOpacity,
                          child: Column(
                            children: [
                              // App title
                              RichText(
                                text: const TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "Telkom",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 32,
                                        fontWeight: FontWeight.w300,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    TextSpan(
                                      text: "Akses",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 32,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: const Text(
                                  "DOW POSTER GENERATOR",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 2.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 60),

                      // ── Loading Bar ────────────────────────────
                      SlideTransition(
                        position: _textSlide,
                        child: FadeTransition(
                          opacity: _textOpacity,
                          child: Column(
                            children: [
                              // Progress bar track
                              Container(
                                width: 200,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Stack(
                                  children: [
                                    // Animated fill
                                    AnimatedBuilder(
                                      animation: _progressAnim,
                                      builder: (_, __) => FractionallySizedBox(
                                        widthFactor: _progressAnim.value,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(4),
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFFFF8A80),
                                                Colors.white,
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Shimmer effect on fill
                                    AnimatedBuilder(
                                      animation: _progressAnim,
                                      builder: (_, __) {
                                        final w = 200.0 * _progressAnim.value;
                                        return Positioned(
                                          left: w - 24,
                                          child: Container(
                                            width: 24,
                                            height: 4,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(4),
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.white.withOpacity(0),
                                                  Colors.white.withOpacity(0.6),
                                                  Colors.white.withOpacity(0),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              // Loading text
                              AnimatedBuilder(
                                animation: _progressAnim,
                                builder: (_, __) {
                                  final pct = (_progressAnim.value * 100).toInt();
                                  String msg = "Memuat aplikasi...";
                                  if (pct > 75) msg = "Hampir selesai...";
                                  if (pct > 95) msg = "Siap!";
                                  return Text(
                                    msg,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.65),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      letterSpacing: 0.5,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Bottom copyright ───────────────────────────
                Positioned(
                  bottom: 30,
                  left: 0,
                  right: 0,
                  child: FadeTransition(
                    opacity: _textOpacity,
                    child: Text(
                      "PT. Telkom Akses Bangka Belitung",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 11,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────
//  HELPER: Animated Background Gradient
// ──────────────────────────────────────────────────────────
class _AnimatedBackground extends StatelessWidget {
  final double progress;
  const _AnimatedBackground({required this.progress});

  @override
  Widget build(BuildContext context) {
    // Interpolate between two dramatic red gradients
    final Color topA = const Color(0xFF6B0000);
    final Color topB = const Color(0xFF9B0000);
    final Color bottomA = const Color(0xFFCC1010);
    final Color bottomB = const Color(0xFFAA0808);

    final top = Color.lerp(topA, topB, progress)!;
    final bottom = Color.lerp(bottomA, bottomB, progress)!;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom, const Color(0xFF3D0000)],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────
//  HELPER: Spinning decorative rings
// ──────────────────────────────────────────────────────────
class _SpinningRings extends StatelessWidget {
  final double angle;
  final double size;
  const _SpinningRings({required this.angle, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring — slow CW
          Transform.rotate(
            angle: angle * 0.4,
            child: _DashedRing(
              diameter: size,
              color: Colors.white.withOpacity(0.06),
              strokeWidth: 1.2,
              dashCount: 24,
            ),
          ),
          // Middle ring — medium CCW
          Transform.rotate(
            angle: -angle * 0.65,
            child: _DashedRing(
              diameter: size * 0.72,
              color: Colors.white.withOpacity(0.10),
              strokeWidth: 1.5,
              dashCount: 16,
            ),
          ),
          // Inner ring — fast CW
          Transform.rotate(
            angle: angle * 1.1,
            child: _DashedRing(
              diameter: size * 0.48,
              color: Colors.white.withOpacity(0.14),
              strokeWidth: 2,
              dashCount: 8,
            ),
          ),
          // Solid accent ring — pulse
          Container(
            width: size * 0.22,
            height: size * 0.22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.12),
                width: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedRing extends StatelessWidget {
  final double diameter;
  final Color color;
  final double strokeWidth;
  final int dashCount;

  const _DashedRing({
    required this.diameter,
    required this.color,
    required this.strokeWidth,
    required this.dashCount,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(diameter, diameter),
      painter: _DashedRingPainter(
        color: color,
        strokeWidth: strokeWidth,
        dashCount: dashCount,
      ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int dashCount;

  _DashedRingPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final dashAngle = (2 * math.pi) / dashCount;
    final gapRatio = 0.45;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * dashAngle;
      final sweepAngle = dashAngle * (1 - gapRatio);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

// ──────────────────────────────────────────────────────────
//  CATATAN INTEGRASI:
//
//  1. Tambahkan import file ini di main.dart:
//     import 'splash_screen.dart';
//
//  2. Ubah `home:` di TelkomPosterApp menjadi:
//     home: const SplashScreen(),
//
//  3. Pastikan 'assets/logo_telkom.png' sudah terdaftar
//     di pubspec.yaml:
//     flutter:
//       assets:
//         - assets/logo_telkom.png
//         - assets/bg_apel_dow.jpg
// ──────────────────────────────────────────────────────────