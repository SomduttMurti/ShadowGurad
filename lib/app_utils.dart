import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';

final FirebaseAuth _auth = FirebaseAuth.instance;

// --- Google Sign-In Logic ---
Future<User?> signInWithGoogle() async {
  try {
    // 1. Start the sign-in process
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    
    // 2. If user cancels, return null
    if (googleUser == null) {
      debugPrint("🔥 Google Sign-In: User cancelled");
      return null;
    }

    // 3. Get authentication details
    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    
    // 4. Create a new credential
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // 5. Sign in to Firebase with the credential
    UserCredential userCredential = await _auth.signInWithCredential(credential);
    
    debugPrint("🔥 Google Sign-In Success: ${userCredential.user?.email}");
    return userCredential.user;
  } catch (e) {
    debugPrint("🔥 ERROR: $e");
    rethrow;
  }
}

// --- Phone OTP Logic ---
Future<void> verifyPhone({
  required String phoneNumber,
  required Function(String verificationId) onCodeSent,
  required Function(FirebaseAuthException e) onError,
}) async {
  await _auth.verifyPhoneNumber(
    phoneNumber: phoneNumber,
    verificationCompleted: (PhoneAuthCredential credential) async {
      await _auth.signInWithCredential(credential);
    },
    verificationFailed: onError,
    codeSent: (String verificationId, int? resendToken) {
      onCodeSent(verificationId);
    },
    codeAutoRetrievalTimeout: (String verificationId) {},
  );
}

Future<User?> signInWithOtp(String verificationId, String smsCode) async {
  try {
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    UserCredential userCredential = await _auth.signInWithCredential(credential);
    return userCredential.user;
  } catch (e) {
    debugPrint("OTP Sign-In Error: $e");
    rethrow;
  }
}

// --- Emergency Location Sending Logic ---
Future<void> sendLocationSms(String phoneNumber, double lat, double lon) async {
  final String message = "ShadowGuard Alert! Intruder detected at your device. Location: https://www.google.com/maps/search/?api=1&query=$lat,$lon";
  final Uri smsLaunchUri = Uri(
    scheme: 'sms',
    path: phoneNumber,
    queryParameters: <String, String>{
      'body': message,
    },
  );
  try {
    if (await canLaunchUrl(smsLaunchUri)) {
      await launchUrl(smsLaunchUri);
    } else {
      debugPrint("Could not launch SMS. Make sure a default SMS app is set.");
    }
  } catch (e) {
    debugPrint("Error sending SMS: $e");
  }
}

Future<void> sendLocationEmail(String email, double lat, double lon) async {
  final String subject = "ShadowGuard Intruder Alert";
  final String body = "An unauthorized attempt was made to access your device. Location: https://www.google.com/maps/search/?api=1&query=$lat,$lon";
  final Uri emailLaunchUri = Uri(
    scheme: 'mailto',
    path: email,
    query: 'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}',
  );
  try {
    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      debugPrint("Could not launch Email app.");
    }
  } catch (e) {
    debugPrint("Error sending Email: $e");
  }
}

// --- UI Components ---
Widget baseScaffold({required String title, required Widget child, List<Widget>? actions}) {
  return Scaffold(
    appBar: AppBar(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      centerTitle: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: actions,
    ),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Center(child: child),
              ),
            ),
          );
        },
      ),
    ),
  );
}

InputDecoration inputDecoration(String hint, IconData icon) {
  return InputDecoration(
    prefixIcon: Icon(icon, color: const Color(0xFF03DAC6)),
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white30),
    filled: true,
    fillColor: Colors.white.withOpacity(0.05),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF03DAC6))),
  );
}

Widget numberPad(Function(String) onDigit, VoidCallback onClear) {
  return SizedBox(
    width: 300,
    child: GridView.builder(
      shrinkWrap: true,
      itemCount: 12,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
      ),
      itemBuilder: (context, i) {
        if (i == 9) return const SizedBox();
        if (i == 11) return IconButton(onPressed: onClear, icon: const Icon(Icons.backspace_outlined, size: 28, color: Colors.white));
        String n = i == 10 ? "0" : "${i + 1}";
        return InkWell(
          onTap: () => onDigit(n),
          borderRadius: BorderRadius.circular(50),
          child: Container(
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.08)),
            child: Center(child: Text(n, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500, color: Colors.white))),
          ),
        );
      },
    ),
  );
}
