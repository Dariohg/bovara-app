import 'package:bovara_multiplatform/core/services/image_service.dart';

class FakeImageService extends ImageService {
  @override
  Future<String?> procesarImagen(String sourcePath) async => sourcePath;

  @override
  Future<void> eliminarImagen(String? path) async {}

  @override
  Future<void> eliminarImagenesAnimal(List<String?> paths) async {}
}
