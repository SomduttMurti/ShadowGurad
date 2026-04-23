import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_utils.dart';
import 'login_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController phoneController = TextEditingController();
  String? _verificationId;
  bool _isLoading = false;

  Future<void> _sendOtp() async {
    if (phoneController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      await verifyPhone(
        phoneNumber: phoneController.text,
        onCodeSent: (id) {
          setState(() {
            _verificationId = id;
            _isLoading = false;
          });
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VerifyOtpScreen(verificationId: id, phone: phoneController.text),
            ),
          );
        },
        onError: (e) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.message}")));
        },
      );
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      User? user = await signInWithGoogle();
      if (user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_email', user.email ?? user.uid);
        if (mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const SetPinScreen()));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sign-In failed: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return baseScaffold(
      title: "ShadowGuard Setup",
      child: Column(
        children: [
          const Icon(Icons.shield_outlined, size: 80, color: Color(0xFF03DAC6)),
          const SizedBox(height: 40),
          const Text("Secure Your Device", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 40),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: inputDecoration("+1 234 567 890", Icons.phone_android),
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _sendOtp,
              child: _isLoading ? const CircularProgressIndicator() : const Text("Send OTP"),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text("OR", style: TextStyle(color: Colors.white24)),
          ),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _handleGoogleSignIn,
              icon: const Icon(Icons.login, color: Colors.white),
              label: const Text("Sign in with Google", style: TextStyle(color: Colors.white)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white24), padding: const EdgeInsets.symmetric(vertical: 12)),
            ),
          ),
        ],
      ),
    );
  }
}

class VerifyOtpScreen extends StatefulWidget {
  final String verificationId;
  final String phone;
  const VerifyOtpScreen({super.key, required this.verificationId, required this.phone});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final TextEditingController otpController = TextEditingController();
  bool _isLoading = false;

  Future<void> _verify() async {
    setState(() => _isLoading = true);
    try {
      User? user = await signInWithOtp(widget.verificationId, otpController.text);
      if (user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_email', widget.phone);
        if (mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const SetPinScreen()));
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid OTP")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return baseScaffold(
      title: "Verify Phone",
      child: Column(
        children: [
          Text("Code sent to ${widget.phone}", style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 40),
          TextField(
            controller: otpController,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 6,
            style: const TextStyle(fontSize: 28, letterSpacing: 8, color: Colors.white),
            decoration: inputDecoration("123456", Icons.lock_outline),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _verify,
              child: _isLoading ? const CircularProgressIndicator() : const Text("Verify & Continue"),
            ),
          ),
        ],
      ),
    );
  }
}

class SetPinScreen extends StatefulWidget {
  const SetPinScreen({super.key});

  @override
  State<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends State<SetPinScreen> {
  String pin = "";

  @override
  Widget build(BuildContext context) {
    return baseScaffold(
      title: "Set Your PIN",
      child: Column(
        children: [
          const Text("Create a 4-digit security PIN", style: TextStyle(fontSize: 18, color: Colors.white70)),
          const SizedBox(height: 40),
          Text("PIN: ${"●" * pin.length}", style: const TextStyle(fontSize: 32, color: Colors.white)),
          const SizedBox(height: 60),
          numberPad((digit) async {
            if (pin.length < 4) setState(() => pin += digit);
            if (pin.length == 4) {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('user_pin', pin);
              if (mounted) {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const PinScreen()), (route) => false);
              }
            }
          }, () {
            if (pin.isNotEmpty) setState(() => pin = pin.substring(0, pin.length - 1));
          }),
        ],
      ),
    );
  }
}
