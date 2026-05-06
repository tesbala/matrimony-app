import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginController extends GetxController {
  var phone = "".obs;
  var otp = "".obs;
  var showOtpField = false.obs;
  var isLoading = false.obs;

  TextEditingController phoneController = TextEditingController();
  TextEditingController otpController = TextEditingController();

  FirebaseAuth auth = FirebaseAuth.instance;
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  // FIX 1: Use a separate "locked" verificationId that only gets set once
  // from codeSent, and is NOT overwritten by codeAutoRetrievalTimeout.
  String verificationId = "";
  bool _verificationIdSet = false; // guard flag

  @override
  void onInit() {
    super.onInit();
    loadSavedPhone();
  }

  // ========== LOAD SAVED PHONE NUMBER ==========
  Future<void> loadSavedPhone() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedPhone = prefs.getString("phone");

    if (savedPhone != null && savedPhone.isNotEmpty) {
      phone.value = savedPhone;
      phoneController.text = savedPhone;
    }
  }

  // ========== PHONE INPUT ==========
  void onPhoneChanged(String value) {
    phone.value = value;
  }

  // ========== OTP INPUT ==========
  void onOtpChanged(String value) {
    otp.value = value;
  }

  Future<void> sendOtp() async {
    if (phone.value.length != 10) {
      Get.snackbar("Invalid", "Enter 10 digit number");
      return;
    }

    isLoading.value = true;

    // Reset the guard for a fresh OTP send
    _verificationIdSet = false;
    verificationId = "";

    String number = "+91${phone.value}";

    try {
      await auth.verifyPhoneNumber(
        phoneNumber: number,
        timeout: const Duration(seconds: 60),

        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-retrieval on Android — sign in automatically
          try {
            UserCredential result = await auth.signInWithCredential(credential);
            if (result.user != null) {
              await checkUserExist();
            }
          } catch (e) {
            Get.snackbar("Error", e.toString(), backgroundColor: Colors.red);
          }
        },

        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;
          Get.snackbar("Error", e.message ?? "OTP Failed",
              backgroundColor: Colors.red, colorText: Colors.white);
        },

        codeSent: (String verId, int? resendToken) {
          // FIX 1: Lock in the verificationId from codeSent only
          verificationId = verId;
          _verificationIdSet = true;

          showOtpField.value = true;
          isLoading.value = false; // FIX 2: stop loading right here, not after a delay

          Get.snackbar("OTP Sent", "OTP sent to $number",
              backgroundColor: Colors.green, colorText: Colors.white);
        },

        codeAutoRetrievalTimeout: (String verId) {
          // FIX 1: Only update verificationId if codeSent never fired.
          // This prevents overwriting a valid verificationId with a stale one.
          if (!_verificationIdSet) {
            verificationId = verId;
          }
        },
      );
    } catch (e) {
      isLoading.value = false;
      Get.snackbar("Error", e.toString(), backgroundColor: Colors.red);
    }
  }

  // ========== VERIFY OTP ==========
  Future<void> submitOtp() async {
    if (verificationId.isEmpty) {
      Get.snackbar("Error", "Please request OTP first",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    isLoading.value = true;

    // STEP 1: Verify OTP with Firebase Auth — separate catch so Firestore
    // errors don't show up as "Invalid OTP"
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp.value.trim(),
      );
      await auth.signInWithCredential(credential);
    } catch (e) {
      // Only OTP/Auth errors reach here
      Get.snackbar(
        "Invalid OTP",
        "Please check your code",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      isLoading.value = false;
      return; // stop here, don't proceed to Firestore
    }

    // STEP 2: OTP was correct — now check Firestore
    // Firestore errors are shown separately so you know the real cause
    try {
      await checkUserExist();
    } catch (e) {
      print("❌ Firestore error in checkUserExist: $e");
      Get.snackbar(
        "Database Error",
        "Login succeeded but could not load your profile. Check Firestore rules.",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: Duration(seconds: 5),
      );
    }

    isLoading.value = false;
  }

  // ========== CHECK IF USER EXISTS IN FIRESTORE ==========
  Future<void> checkUserExist() async {
    String docId = phone.value;

    DocumentSnapshot userDoc =
    await firestore.collection("userList").doc(docId).get();

    if (userDoc.exists) {
      await savePhoneNumber(phone.value);

      Get.snackbar("Welcome Back!", "Login Successful",
          backgroundColor: Colors.green, colorText: Colors.white);

      Get.toNamed('/nav', arguments: docId);
    } else {
      Get.snackbar("New User", "Please complete profile",
          backgroundColor: Colors.blue, colorText: Colors.white);

      Get.toNamed('/updateprofile', arguments: phone.value);
    }
  }

  // ========== SAVE PHONE NUMBER TO SHARED PREFERENCES ==========
  Future<void> savePhoneNumber(String phoneNumber) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString("phone", phoneNumber);
      print("✅ Phone number saved: $phoneNumber");
    } catch (e) {
      print("❌ Error saving phone number: $e");
    }
  }

  // ========== CLEAR SAVED PHONE NUMBER (FOR LOGOUT) ==========
  Future<void> clearSavedPhone() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove("phone");
      phone.value = "";
      phoneController.clear();
      print("✅ Phone number cleared");
    } catch (e) {
      print("❌ Error clearing phone number: $e");
    }
  }
}