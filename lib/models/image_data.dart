class ImageData {
  final String imageUrl;
  final String? batchId;
  final bool isOriginal;
  final List<String> scenes;
  final String customPrompt;
  final DateTime? createdAt;

  ImageData({
    required this.imageUrl,
    this.batchId,
    this.isOriginal = false,
    required this.scenes,
    required this.customPrompt,
    this.createdAt,
  });
}
