import 'dart:async';

import 'package:flutter/material.dart';

import 'login.dart';

/// Splash screen Flutter versi sederhana (simulasi progress + ring RPM).
///
/// Catatan:
/// - File ini tidak memakai Tailwind/HTML.
/// - UI dibuat mendekati ide splash Anda: ada progress bar, teks status, dan
///   "RPM ring" yang animatif.
class SplashScreen extends StatefulWidget {
  /// Callback dipanggil saat splash selesai.
  final VoidCallback onDone;

  /// Versi aplikasi yang ditampilkan.
  final String version;

  const SplashScreen({
    super.key,
    required this.onDone,
    this.version = 'v3.2.0',
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ringController;

  Timer? _timer;
  Timer? _telemetryTimer;

  double _progress = 0;
  int _rpm = 0;
  int _logIndex = 0;

  final _logs = <String>[
    'Injecting high-performance fuel mapping...',
    'Warming up sparks on cylinder block 1-4...',
    'Tuning air-fuel ratio variables...',
    'Sytel diagnostic sensors: OK',
    'Checking exhaust backpressure sensors...',
    'Custom decal maps aligned to Home.png specs...',
    'ECU fully flashed. Safe rev-limit set to 10,000 RPM.',
  ];

  @override
  void initState() {
    super.initState();

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Simulasi engine init (progress)
    _timer = Timer.periodic(const Duration(milliseconds: 90), (_) {
      if (!mounted) return;

      final inc = 2 + (DateTime.now().millisecond % 6);
      _progress = (_progress + inc).clamp(0, 100);

      // RPM mengikuti progress
      _rpm = ((_progress / 100) * 8200).floor();

      // update ring
      _ringController.value = _progress / 100;

      // update log
      final threshold = _logIndex * 14;
      if (_progress > threshold && _logIndex < _logs.length) {
        setState(() => _logIndex++);
      }

      if (_progress >= 100) {
        _timer?.cancel();
        _telemetryTimer?.cancel();
        _onFinished();
      } else {
        setState(() {});
      }
    });

    // Simulasi nilai waktu/telemetri ringan (sekadar membuat UI terasa hidup)
    _telemetryTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  void _onFinished() {
    // Delay kecil agar animasi selesai dulu.
    Future<void>.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _telemetryTimer?.cancel();
    _ringController.dispose();
    super.dispose();
  }

  String _currentTimeId() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final ss = now.second.toString().padLeft(2, '0');
    return 'LIMIT: 10,000 RPM | $hh:$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final done = _progress >= 100;
    final ringProgress = _ringController.value;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Background soft shapes
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFFF6F6), Color(0xFFFFFFFF)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Header status
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Opacity(
                              opacity: 0.55,
                              child: Text(
                                'ECU LINK ESTABLISHED',
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.6,
                                  color: Color(0xFF52525B),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Opacity(
                            opacity: 0.55,
                            child: Text(
                              widget.version,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color: Color(0xFF52525B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Center branding
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 220,
                            height: 220,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // outer ring
                                SizedBox(
                                  width: 196,
                                  height: 196,
                                  child: DecoratedBox(
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFF4F4F5),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 196,
                                  height: 196,
                                  child: Stack(
                                    children: [
                                      // base ring
                                      Center(
                                        child: CustomPaint(
                                          size: const Size(196, 196),
                                          painter: _RingPainter(
                                            progress: 0,
                                            color: const Color(0xFFF4F4F5),
                                          ),
                                        ),
                                      ),
                                      // progress ring
                                      Center(
                                        child: CustomPaint(
                                          size: const Size(196, 196),
                                          painter: _RingPainter(
                                            progress: ringProgress,
                                            color: const Color(0xFFEF4444),
                                          ),
                                        ),
                                      ),
                                      // logo placeholder
                                      Center(
                                        child: Container(
                                          width: 150,
                                          height: 90,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFFE4E4E7),
                                            ),
                                          ),
                                          child: const Center(
                                            child: Text(
                                              'Wacana Style',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w900,
                                                color: Color(0xFF111827),
                                                fontFamily: 'monospace',
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Wacana Style',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.4,
                              color: Color(0xFF18181B),
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tools',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFEF4444),
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(height: 18),

                          // engine status and rpm
                          SizedBox(
                            width: 320,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Opacity(
                                        opacity: done ? 0.85 : 0.6,
                                        child: Text(
                                          done
                                              ? 'Engine warm-up complete. Ignition ready!'
                                              : _logs[_logIndex.clamp(
                                                  0,
                                                  _logs.length - 1,
                                                )],
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: 'monospace',
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: done
                                                ? const Color(0xFF16A34A)
                                                : const Color(0xFF52525B),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: Text(
                                        _rpm.toString(),
                                        style: TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: done
                                              ? const Color(0xFFDC2626)
                                              : const Color(0xFFDC2626),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),

                                // Progress bar
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE4E4E7),
                                      border: Border.all(
                                        color: const Color(0xFFE4E4E7),
                                      ),
                                    ),
                                    child: FractionallySizedBox(
                                      widthFactor: _progress / 100,
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(0xFF111827),
                                              Color(0xFFEF4444),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Opacity(
                                  opacity: 0.55,
                                  child: Text(
                                    _currentTimeId(),
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                      color: Color(0xFF52525B),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Launch hint (pindah automatically saat selesai)
                    AnimatedOpacity(
                      opacity: done ? 1 : 0,
                      duration: const Duration(milliseconds: 350),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF111827),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFEF4444,
                                  ).withOpacity(0.12),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Text(
                              'START ENGINE',
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: 'monospace',
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Sentuh untuk menghidupkan mesin',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF6B7280),
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Footer
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Text(
                        'PT WACANA STYLE MEDIA © 2026 • RACING DIVISION',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: Color(0xFF6B7280),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress; // 0..1
  final Color color;

  _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = (size.shortestSide / 2) - 10;

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    // draw full background ring (faint)
    // (progress ring handled by arc)

    // arc: start at top, -90deg
    final startAngle = -1.57079632679;
    final sweep = (progress.clamp(0, 1)) * 6.28318530718;

    basePaint.color = color.withOpacity(0.18);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      6.28318530718,
      false,
      basePaint,
    );

    basePaint.color = color;
    basePaint.strokeWidth = 6.5;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweep,
      false,
      basePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
