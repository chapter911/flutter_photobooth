import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/booth_provider.dart';
import '../models/frame_model.dart';

class FrameSelectionScreen extends StatelessWidget {
  const FrameSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final frames = context.watch<BoothProvider>().frames;

    return Container(
      padding: const EdgeInsets.all(40),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          Text(
            'PILIH FRAME ANDA',
            style: Theme.of(context).textTheme.displayMedium,
          ).animate().fadeIn().slideY(begin: -0.5, end: 0),

          const SizedBox(height: 40),

          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 30,
                mainAxisSpacing: 30,
                childAspectRatio: 0.8,
              ),
              itemCount: frames.length,
              itemBuilder: (context, index) {
                final frame = frames[index];
                return FrameCard(frame: frame, index: index);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class FrameCard extends StatelessWidget {
  final FrameModel frame;
  final int index;

  const FrameCard({super.key, required this.frame, required this.index});

  @override
  Widget build(BuildContext context) {
    return InkWell(
          onTap: () {
            context.read<BoothProvider>().selectFrame(frame);
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white12, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Column(
                children: [
                  Expanded(child: Image.asset(frame.path, fit: BoxFit.contain)),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      '${frame.slotCount} Shots',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(delay: (index * 100).ms)
        .scale(begin: const Offset(0.9, 0.9));
  }
}
