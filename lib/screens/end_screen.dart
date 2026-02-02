import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:async';
import '../providers/booth_provider.dart';

class EndScreen extends StatefulWidget {
  const EndScreen({super.key});

  @override
  State<EndScreen> createState() => _EndScreenState();
}

class _EndScreenState extends State<EndScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAutoReset();
  }

  void _startAutoReset() {
    _timer = Timer(const Duration(seconds: 8), () {
      if (mounted) {
        context.read<BoothProvider>().resetSession();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite, color: Colors.pink, size: 100)
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(begin: const Offset(1, 1), end: const Offset(1.2, 1.2)),

            const SizedBox(height: 40),

            Text(
              'TERIMA KASIH!',
              style: Theme.of(context).textTheme.displayLarge,
            ).animate().fadeIn().moveY(begin: 20, end: 0),

            const SizedBox(height: 20),

            Text(
              'Silakan ambil foto cetak Anda.',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
