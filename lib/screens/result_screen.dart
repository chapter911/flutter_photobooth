import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../providers/booth_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  File? _finalImage;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _processImage();
  }

  Future<void> _processImage() async {
    setState(() => _isProcessing = true);
    // Wait for the widget to render fully before capturing
    await Future.delayed(const Duration(milliseconds: 1000));

    try {
      final imageBytes = await _screenshotController.capture();
      if (imageBytes != null) {
        final directory = await getApplicationDocumentsDirectory();
        final imagePath = await File(
          '${directory.path}/photobooth_${DateTime.now().millisecondsSinceEpoch}.png',
        ).create();
        await imagePath.writeAsBytes(imageBytes);
        setState(() {
          _finalImage = imagePath;
        });
      }
    } catch (e) {
      debugPrint("Error capturing screenshot: $e");
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _printImage() async {
    if (_finalImage == null) return;

    final image = await _finalImage!.readAsBytes();
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async {
        final doc = pw.Document();
        final imageProvider = pw.MemoryImage(image);
        doc.addPage(
          pw.Page(
            build: (pw.Context context) {
              return pw.Center(
                child: pw.Image(imageProvider, fit: pw.BoxFit.contain),
              );
            },
          ),
        );
        return doc.save();
      },
    );
  }

  void _showQrPlaceholder(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.qr_code_2, size: 200, color: Colors.black),
            const SizedBox(height: 20),
            Text(
              "Scan to Download",
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.black),
            ),
            const Text("(Simulation)", style: TextStyle(color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Row(
        children: [
          // Left Side: The Image (or Processing View)
          Expanded(
            flex: 3,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: _isProcessing
                    ? const CircularProgressIndicator()
                    : (_finalImage != null
                          ? Image.file(_finalImage!)
                          : _buildCompositionWidget(
                              context,
                            ) // Fallback/Hidden Source
                            ),
              ),
            ),
          ),

          // Right Side: Controls
          Expanded(
            flex: 1,
            child: Container(
              color: const Color(0xFF222222),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Your Photo!",
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  const SizedBox(height: 40),

                  _buildActionButton(
                    context,
                    label: "PRINT",
                    icon: Icons.print,
                    onTap: _printImage,
                  ),
                  const SizedBox(height: 20),

                  _buildActionButton(
                    context,
                    label: "DOWNLOAD",
                    icon: Icons.qr_code,
                    onTap: () => _showQrPlaceholder(context),
                  ),
                  const SizedBox(height: 20),

                  _buildActionButton(
                    context,
                    label: "GIF",
                    icon: Icons.animation,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("GIF Saved (Simulated)")),
                      );
                    },
                  ),

                  const Spacer(),

                  _buildActionButton(
                    context,
                    label: "FINISH",
                    icon: Icons.check,
                    color: Colors.green,
                    onTap: () => context.read<BoothProvider>().goToEndScreen(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // This widget is captured by ScreenshotController
  // Note: We need to render it somewhere for capture to work usually,
  // or use captureFromWidget (which is slower but cleaner).
  // Let's use captureFromWidget logic or keep it in tree but hidden/behind.
  // For simplicity: We render it on screen first, then replace with image.
  Widget _buildCompositionWidget(BuildContext context) {
    final provider = context.read<BoothProvider>();
    final photos = provider.capturedPhotos;
    final frame = provider.selectedFrame;

    if (frame == null) return const SizedBox();

    return Screenshot(
      controller: _screenshotController,
      child: Container(
        // Canvas
        width: 600, // Fixed resolution for consistency
        height: 800,
        decoration: const BoxDecoration(color: Colors.white),
        child: Stack(
          children: [
            // The Frame Image (Background)
            Positioned.fill(child: Image.asset(frame.path, fit: BoxFit.cover)),

            // The Photos placed in center
            // Assuming the frame has a central area.
            // We'll place a 2x2 grid in the specific padding area.
            // Adjust padding to fit "inside" the frame border roughly so it looks good.
            Padding(
              padding: const EdgeInsets.all(80.0), // Approximate border width
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.0,
                ),
                itemCount: photos.length,
                itemBuilder: (ctx, index) {
                  return Image.file(
                    File(photos[index].path),
                    fit: BoxFit.cover,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    Color? color,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? Theme.of(context).primaryColor,
          padding: const EdgeInsets.symmetric(vertical: 20),
        ),
      ),
    ).animate().fadeIn().scale();
  }
}
