import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_utils.dart';

class CapturedImagesScreen extends StatefulWidget {
  const CapturedImagesScreen({super.key});

  @override
  State<CapturedImagesScreen> createState() => _CapturedImagesScreenState();
}

class _CapturedImagesScreenState extends State<CapturedImagesScreen> {
  List<File> imageFiles = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  Future<void> _loadImages() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final String email = prefs.getString('user_email') ?? "default";
    final directory = await getApplicationDocumentsDirectory();
    final userDir = Directory("${directory.path}/$email");

    if (await userDir.exists()) {
      final List<FileSystemEntity> files = userDir.listSync();
      final List<File> suspects = files
          .whereType<File>()
          .where((file) => file.path.contains('suspect_') && file.path.endsWith('.jpg'))
          .toList();

      suspects.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));

      setState(() {
        imageFiles = suspects;
        isLoading = false;
      });
    } else {
      setState(() {
        imageFiles = [];
        isLoading = false;
      });
    }
  }

  void _deleteImage(File file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Photo?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              file.deleteSync();
              Navigator.pop(context);
              _loadImages();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return baseScaffold(
      title: "Suspect Gallery",
      child: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF03DAC6)))
          : imageFiles.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo_library_outlined, size: 64, color: Colors.white24),
                      SizedBox(height: 16),
                      Text("No suspects captured yet", style: TextStyle(color: Colors.white54, fontSize: 18)),
                    ],
                  ),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: imageFiles.length,
                  itemBuilder: (context, index) {
                    final file = imageFiles[index];
                    return GestureDetector(
                      onTap: () => _showFullScreenImage(file),
                      onLongPress: () => _deleteImage(file),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(file, fit: BoxFit.cover),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [Colors.black87, Colors.transparent],
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(12),
                                  child: Text(
                                    _formatDate(file.lastModifiedSync()),
                                    style: const TextStyle(color: Colors.white, fontSize: 12),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  void _showFullScreenImage(File file) {
    String? locationInfo;
    if (file.path.contains('_lat')) {
      try {
        final parts = file.path.split('_');
        final lat = parts.firstWhere((p) => p.startsWith('lat')).replaceAll('lat', '');
        final long = parts.firstWhere((p) => p.startsWith('long')).replaceAll('long', '').replaceAll('.jpg', '');
        locationInfo = "Lat: $lat, Long: $long";
      } catch (_) {}
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(locationInfo ?? "Suspect Detail", style: const TextStyle(fontSize: 14, color: Colors.white70)),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () {
                  Navigator.pop(context);
                  _deleteImage(file);
                },
              ),
            ],
          ),
          body: Center(child: Image.file(file)),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }
}
