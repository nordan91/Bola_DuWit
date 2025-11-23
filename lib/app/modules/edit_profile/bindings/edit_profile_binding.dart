import 'package:get/get.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileBinding extends Bindings {
  @override
  void dependencies() {
    // Tidak perlu lazyPut ApiProvider karena sudah ada dari HomeBinding
    Get.lazyPut<EditProfileController>(() => EditProfileController());
  }
}
