import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Picks a profile photo and keeps it in the app's private storage.
/// Wrapped in an interface so ViewModels can be tested with a fake.
abstract interface class PhotoPickerService {
  /// Picks an image from the gallery and copies it into app storage.
  /// Returns the permanent path, or null when the user cancels.
  Future<String?> pickFromGallery();

  /// Deletes every stored photo except [keepPath] (null deletes all).
  Future<void> deleteAllExcept(String? keepPath);
}

/// image_picker returns a temporary file, so it is copied into
/// `<app documents>/profile_photos/` (private to the app, removed on uninstall).
class ImagePickerPhotoService implements PhotoPickerService {
  ImagePickerPhotoService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  static const _folderName = 'profile_photos';

  final ImagePicker _picker;

  Future<Directory> _photoFolder() async {
    final documents = await getApplicationDocumentsDirectory();
    final folder = Directory('${documents.path}${Platform.pathSeparator}$_folderName');
    await folder.create(recursive: true);
    return folder;
  }

  @override
  Future<String?> pickFromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final folder = await _photoFolder();
    final dot = picked.path.lastIndexOf('.');
    final extension = dot == -1 ? '.jpg' : picked.path.substring(dot);
    // A new file name per pick avoids showing a cached old image.
    final target = '${folder.path}${Platform.pathSeparator}'
        'photo_${DateTime.now().millisecondsSinceEpoch}$extension';
    final saved = await File(picked.path).copy(target);
    return saved.path;
  }

  @override
  Future<void> deleteAllExcept(String? keepPath) async {
    final folder = await _photoFolder();
    await for (final entity in folder.list()) {
      if (entity is File && entity.path != keepPath) {
        await entity.delete();
      }
    }
  }
}
