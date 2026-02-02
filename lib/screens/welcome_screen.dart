import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/booth_provider.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Theme.of(context).colorScheme.surface, Colors.black],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
                  'SELAMAT DATANG DI\nPHOTOBOOTH KAMI!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: Theme.of(context).primaryColor,
                    shadows: [
                      Shadow(
                        blurRadius: 20,
                        color: Theme.of(context).primaryColor,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                )
                .animate()
                .fadeIn(duration: 1000.ms)
                .scale(delay: 500.ms)
                .shimmer(delay: 1500.ms, duration: 1000.ms),

            const SizedBox(height: 50),

            ElevatedButton(
                  onPressed: () {
                    context.read<BoothProvider>().startSession();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 80,
                      vertical: 30,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  child: const Text('START'),
                )
                .animate(
                  onPlay: (controller) => controller.repeat(reverse: true),
                )
                .scaleXY(
                  begin: 1.0,
                  end: 1.1,
                  duration: 1000.ms,
                  curve: Curves.easeInOut,
                ),
          ],
        ),
      ),
    );
  }
}
