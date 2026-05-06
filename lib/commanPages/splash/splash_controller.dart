// ========== SPLASH CONTROLLER ==========
import 'dart:developer';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
class SplashController extends GetxController with GetTickerProviderStateMixin {
  @override
  void onInit() {
    super.onInit();
    _navigateToHome();
  }
  void _navigateToHome() async {
    await Future.delayed(const Duration(milliseconds: 3000));
    log("======== CHECKING CONNECTION ========");
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      log("❌ NO INTERNET CONNECTION");
      log("Redirecting to: '/no-more-internet'");
      Get.offAllNamed('/no-more-intrnet');
      return;
    }
    log("✅ INTERNET CONNECTED");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? phone = prefs.getString("phone");
    if (phone != null && phone.isNotEmpty) {
      log("✅ USER LOGGED IN (Phone: $phone)");
      log("Redirecting to: '/nav'");
      Get.offAllNamed('/nav');
    } else {
      log("❌ USER NOT LOGGED IN");
      log("Redirecting to: '/Login'");
      Get.offAllNamed('/Login');
    }
  }

}