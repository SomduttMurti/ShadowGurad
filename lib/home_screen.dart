import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_utils.dart';
import 'captured_images.dart';
import 'registration_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    // Lock the app by navigating back to the Pin screen
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const PinScreen()),
      (route) => false,
    );
  }

  Future<void> _resetApp(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Wipe all local "collected" data
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const RegistrationScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ShadowGuard Active", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline, color: Color(0xFF03DAC6)),
            onPressed: () => _logout(context),
            tooltip: "Lock App",
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF03DAC6).withOpacity(0.1),
                ),
                child: const Icon(Icons.verified_user, size: 100, color: Color(0xFF03DAC6)),
              ),
              const SizedBox(height: 40),
              const Text("Safe & Protected", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 12),
              const Text("Intruder detection is active", style: TextStyle(fontSize: 16, color: Colors.white54)),
              const SizedBox(height: 64),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CapturedImagesScreen())),
                  icon: const Icon(Icons.photo_library),
                  label: const Text("Suspect Gallery", style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => _resetApp(context),
                child: const Text("Reset App / Logout User", style: TextStyle(color: Colors.redAccent, fontSize: 14)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
