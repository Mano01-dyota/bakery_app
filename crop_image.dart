import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  print('Loading image...');
  final file = File('assets/images/app_icon.png');
  if (!file.existsSync()) {
    print('app_icon.png not found');
    return;
  }
  
  final image = img.decodeImage(file.readAsBytesSync());
  if (image == null) {
    print('Failed to decode image');
    return;
  }

  print('Cropping image into a circle...');
  final size = image.width < image.height ? image.width : image.height;
  final center = size / 2.0;
  // Make radius slightly smaller to avoid anti-aliasing artifacts on the edge
  final radius = (size / 2.0) - 2.0;
  
  final newImage = img.Image(width: size, height: size, numChannels: 4);
  
  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      final dx = x - center;
      final dy = y - center;
      if (dx * dx + dy * dy <= radius * radius) {
        newImage.setPixel(x, y, image.getPixel(x, y));
      } else {
        newImage.setPixelRgba(x, y, 0, 0, 0, 0);
      }
    }
  }
  
  print('Saving splash_icon_circle.png...');
  File('assets/images/splash_icon_circle.png').writeAsBytesSync(img.encodePng(newImage));
  print('Done!');
}
