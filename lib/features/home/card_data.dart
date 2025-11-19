import 'dart:io';

class CardData {
  File? image;
  String? originalImageUrl;
  List<String> selectedScenes = [];
  String customPrompt = '';

  CardData();

  CardData copy() {
    final copied = CardData();
    copied.image = image;
    copied.originalImageUrl = originalImageUrl;
    copied.selectedScenes = List<String>.from(selectedScenes);
    copied.customPrompt = customPrompt;
    return copied;
  }
}
