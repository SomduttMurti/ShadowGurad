import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_utils.dart';
import 'home_screen.dart';
import 'main.dart';

class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String enteredPin = "";
  CameraController? _camera;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (cameras.isEmpty) return;
    try {
      final front = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.front, orElse: () => cameras.first);
      _camera = CameraController(front, ResolutionPreset.low, enableAudio: false);
      await _camera!.initialize();
      if (mounted) setState(() => _initialized = true);
    } catch (e) {
      debugPrint("Camera error: $e");
    }
  }

  Future<void> _triggerSecurity() async {
    Position? pos;
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      }
    } catch (e) {
      debugPrint("Loc error: $e");
    }

    final prefs = await SharedPreferences.getInstance();
    final String userIdentity = prefs.getString('user_email') ?? "default";

    // 1. Send Location via Email/SMS if coordinates found
    if (pos != null) {
      // If it looks like an email, send email alert
      if (userIdentity.contains("@")) {
        await sendLocationEmail(userIdentity, pos.latitude, pos.longitude);
      } 
      // If it looks like a phone number, send SMS alert
      else {
        await sendLocationSms(userIdentity, pos.latitude, pos.longitude);
      }
    }

    // 2. Capture and Save Photo
    if (_initialized && _camera != null) {
      try {
        final img = await _camera!.takePicture();
        final dir = await getApplicationDocumentsDirectory();
        final userDir = Directory("${dir.path}/$userIdentity");
        if (!await userDir.exists()) await userDir.create(recursive: true);
        
        final path = "${userDir.path}/suspect_${DateTime.now().millisecondsSinceEpoch}${pos != null ? "_lat${pos.latitude}_long${pos.longitude}" : ""}.jpg";
        await img.saveTo(path);
      } catch (e) {
        debugPrint("Photo capture error: $e");
      }
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return baseScaffold(
      title: "Unlock ShadowGuard",
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_person, size: 60, color: Color(0xFF03DAC6)),
          const SizedBox(height: 40),
          Text("PIN: ${"●" * enteredPin.length}", style: const TextStyle(fontSize: 32, color: Colors.white)),
          const SizedBox(height: 60),
          numberPad((digit) async {
            if (enteredPin.length < 4) setState(() => enteredPin += digit);
            if (enteredPin.length == 4) {
              final prefs = await SharedPreferences.getInstance();
              if (enteredPin == prefs.getString('user_pin')) {
                if (mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  );
                }
              } else {
                _triggerSecurity(); // Trigger security on wrong PIN
                setState(() => enteredPin = "");
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("Incorrect PIN - Security Alert Triggered"),
                    backgroundColor: Colors.redAccent,
                  ));
                }
              }
            }
          }, () {
            if (enteredPin.isNotEmpty) setState(() => enteredPin = enteredPin.substring(0, enteredPin.length - 1));
          }),
        ],
      ),
    );
  }
}
