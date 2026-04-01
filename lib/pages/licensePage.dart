import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:cloud_firestore/cloud_firestore.dart';

class LicensePage extends StatefulWidget {
  final String uid;

  const LicensePage({super.key, required this.uid});

  @override
  State<LicensePage> createState() => _LicensePageState();
}

class _LicensePageState extends State<LicensePage> {

  String licenseImage = "";
  String validIdImage = "";
  String selfieImage = "";

  bool isVerified = false;
  bool isLoading = true;
  bool hasChanges = false;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  // ================= LOAD USER =================
  Future<void> loadUserData() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection("user")
          .doc(widget.uid)
          .get();

      if (!mounted) return;

      if (doc.exists) {
        final data = doc.data()!;

        setState(() {
          licenseImage = data["licenseimage"] ?? "";
          validIdImage = data["valididimage"] ?? "";
          selfieImage = data["selfie"] ?? "";
          isVerified = data["isverified"] ?? false;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }

    } catch (e) {
      debugPrint("LOAD ERROR: $e");
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // ================= PICK IMAGE =================
  Future<String> pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);

      if (picked == null) return "";

      File file = File(picked.path);
      final bytes = await file.readAsBytes();

      img.Image? original = img.decodeImage(bytes);
      if (original == null) return "";

      img.Image resized = img.copyResize(original, width: 400);
      List<int> compressed = img.encodeJpg(resized, quality: 70);

      return base64Encode(compressed);
    } catch (e) {
      debugPrint("IMAGE ERROR: $e");
      return "";
    }
  }

  // ================= SAVE =================
  Future<void> saveData() async {
    try {
      await FirebaseFirestore.instance
          .collection("user")
          .doc(widget.uid)
          .update({
        "licenseimage": licenseImage,
        "valididimage": validIdImage,
        "selfie": selfieImage,
      });

      if (!mounted) return;

      setState(() {
        hasChanges = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saved successfully")),
      );

    } catch (e) {
      debugPrint("SAVE ERROR: $e");
    }
  }

  // ================= SAFE IMAGE =================
  Widget safeImage(String image) {
    try {
      if (image.isEmpty) {
        return const Icon(Icons.image);
      }

      return Image.memory(
        base64Decode(image),
        fit: BoxFit.cover,
      );
    } catch (e) {
      return const Icon(Icons.broken_image);
    }
  }

  // ================= BACK =================
  Future<bool> handleBack() async {
    if (!hasChanges) return true;

    bool? exit = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Unsaved Changes"),
        content: const Text("Leave without saving?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Stay"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Leave"),
          ),
        ],
      ),
    );

    return exit ?? false;
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return WillPopScope(
      onWillPop: handleBack,
      child: Scaffold(
        backgroundColor: Colors.white,

        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text("License and Documents"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              if (await handleBack()) {
                Navigator.pop(context);
              }
            },
          ),
        ),

        body: Column(
          children: [

            // STATUS
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              color: isVerified ? Colors.black : Colors.grey[400],
              child: Column(
                children: [
                  Text(
                    isVerified
                        ? "ACCOUNT VERIFIED"
                        : "ACCOUNT NOT VERIFIED",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    isVerified
                        ? "You can now book cars."
                        : "Upload documents to verify.",
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(15),
                children: [

                  buildCard("Driver’s License", licenseImage, () async {
                    final img = await pickImage();
                    if (img.isNotEmpty) {
                      setState(() {
                        licenseImage = img;
                        hasChanges = true;
                      });
                    }
                  }),

                  buildCard("Government ID", validIdImage, () async {
                    final img = await pickImage();
                    if (img.isNotEmpty) {
                      setState(() {
                        validIdImage = img;
                        hasChanges = true;
                      });
                    }
                  }),

                  buildCard("Selfie with ID", selfieImage, () async {
                    final img = await pickImage();
                    if (img.isNotEmpty) {
                      setState(() {
                        selfieImage = img;
                        hasChanges = true;
                      });
                    }
                  }),

                  const SizedBox(height: 30),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    onPressed: saveData,
                    child: const Text(
                      "Save Changes",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= CARD =================
  Widget buildCard(String title, String image, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [

          Container(
            width: 60,
            height: 60,
            color: Colors.grey[300],
            child: safeImage(image),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
            ),
            onPressed: onTap,
            child: const Text(
              "Upload",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}