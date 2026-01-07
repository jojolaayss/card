import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:saees_cards/services/api.dart';

class ImageScreen extends StatefulWidget {
  const ImageScreen({super.key});

  @override
  State<ImageScreen> createState() => _ImageScreenState();
}

class _ImageScreenState extends State<ImageScreen> {
  final ImagePicker picker = ImagePicker();
  bool isUploading = false;
  String? uploadMessage;

  Future<void> pickAndUpload(ImageSource source) async {
    try {
      final XFile? pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          isUploading = true;
          uploadMessage = null;
        });
        File file = File(pickedFile.path);

        final response = await Api.upload(file, '/vendor/uploader');

        setState(() {
          isUploading = false;
          if (response.statusCode == 200) {
            uploadMessage = "تم  تخرين بنجاح ";
          } else {
            uploadMessage = "فشل : ${response.statusCode}";
          }
        });
      } else {
        setState(() {
          uploadMessage = "No image selected.";
        });
      }
    } catch (e) {
      setState(() {
        isUploading = false;
        uploadMessage = "Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pick Image")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isUploading) const CircularProgressIndicator(),
            if (uploadMessage != null) Text(uploadMessage!),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => pickAndUpload(ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text("Take Photo"),
            ),
            ElevatedButton.icon(
              onPressed: () => pickAndUpload(ImageSource.gallery),
              icon: const Icon(Icons.photo),
              label: const Text("Pick from Gallery"),
            ),
          ],
        ),
      ),
    );
  }
}
