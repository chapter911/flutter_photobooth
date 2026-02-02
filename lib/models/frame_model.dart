class FrameModel {
  final String id;
  final String path;
  final int slotCount; // Number of photos needed

  FrameModel({
    required this.id,
    required this.path,
    this.slotCount = 4, // Default to 4 as per example
  });
}
