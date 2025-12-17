import 'dart:typed_data';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  // Using provided config: cloudName = dkrarxifi, unsigned preset = salon-unsigned
  static const String cloudName = 'dkrarxifi';
  static const String uploadPreset = 'salon-unsigned';

  final CloudinaryPublic _cloudinary = CloudinaryPublic(cloudName, uploadPreset, cache: false);

  /// Upload an [XFile] (from image_picker) - works on web and mobile.
  Future<String?> uploadXFile(XFile file, {String? folder}) async {
    try {
      print('📸 CloudinaryService: Starting upload for file: ${file.name}');
      final bytes = await file.readAsBytes();
      print('📸 CloudinaryService: File read successfully. Size: ${bytes.length} bytes');
      final result = await uploadBytes(bytes, file.name, folder: folder);
      print('📸 CloudinaryService: Upload result: $result');
      return result;
    } catch (e) {
      print('❌ CloudinaryService Error reading file bytes: $e');
      return null;
    }
  }

  /// Upload raw bytes to Cloudinary
  Future<String?> uploadBytes(Uint8List bytes, String fileName, {String? folder}) async {
    try {
      print('📸 CloudinaryService: Uploading $fileName to Cloudinary (folder: ${folder ?? 'salon_app'})');
      final response = await _cloudinary.uploadFile(
        CloudinaryFile.fromBytesData(
          bytes,
          identifier: fileName,
          resourceType: CloudinaryResourceType.Image,
          folder: folder ?? 'salon_app',
        ),
      );
      print('📸 CloudinaryService: Upload successful! URL: ${response.secureUrl}');
      return response.secureUrl;
    } catch (e) {
      print('❌ CloudinaryService Error uploading to Cloudinary: $e');
      return null;
    }
  }
}