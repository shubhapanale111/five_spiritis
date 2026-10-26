import 'package:flutter_test/flutter_test.dart';
import 'package:five_spirits/core/widgets/image_picker_sheet.dart';

void main() {
  test('camera-only uploads offer no gallery source', () {
    expect(ImagePickerSheet.availableSources(cameraOnly: true), [
      ImagePickerSource.camera,
    ]);
  });

  test('standard uploads retain camera and gallery sources', () {
    expect(ImagePickerSheet.availableSources(), [
      ImagePickerSource.camera,
      ImagePickerSource.gallery,
    ]);
  });
}
