import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  print('Loading app_icon.png...');
  final file = File('assets/images/app_icon.png');
  if (!file.existsSync()) {
    print('Error: app_icon.png not found');
    return;
  }
  
  final image = img.decodeImage(file.readAsBytesSync());
  if (image == null) {
    print('Error: failed to decode');
    return;
  }

  // Sample the background color from the top center (safely away from transparent corners and the central logo)
  final bgColor = image.getPixelSafe(image.width ~/ 2, 5);
  
  // Create a new image filled completely with that solid background color
  final newImage = img.Image(width: image.width, height: image.height, numChannels: 4);
  for (var p in newImage) {
    p.set(bgColor);
  }
  
  // Composite the original image over the solid background to fill in any transparent rounded corners
  img.compositeImage(newImage, image);
  
  final outputPath = 'assets/images/splash_icon_solid.png';
  File(outputPath).writeAsBytesSync(img.encodePng(newImage));
  print('Successfully created $outputPath with filled corners!');
}
