import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProfilePage extends StatefulWidget {
  final String uid;

  const EditProfilePage({super.key, required this.uid});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {

  final usernameController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  final houseController = TextEditingController();
  final barangayController = TextEditingController();
  final cityController = TextEditingController();
  final provinceController = TextEditingController();
  final postalController = TextEditingController();

  String profileImage = "";

  bool controllersInitialized = false; // 🔥 IMPORTANT

  // ================= IMAGE UPLOAD =================
  Future<void> pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source);

      if (picked == null) return;

      File file = File(picked.path);

      img.Image? original = img.decodeImage(await file.readAsBytes());
      if (original == null) return;

      img.Image resized = img.copyResize(original, width: 250);
      List<int> compressed = img.encodeJpg(resized, quality: 70);

      String base64Image = base64Encode(compressed);

      // 🔥 SAVE TO FIRESTORE
      await FirebaseFirestore.instance
          .collection("user")
          .doc(widget.uid)
          .update({
        "profileimage": base64Image,
      });

      setState(() {
        profileImage = base64Image;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile image updated")),
      );

    } catch (e) {
      debugPrint("IMAGE ERROR: $e");
    }
  }

  void chooseImageSource(){
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo),
            title: const Text("Gallery"),
            onTap: (){
              Navigator.pop(context);
              pickImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text("Camera"),
            onTap: (){
              Navigator.pop(context);
              pickImage(ImageSource.camera);
            },
          ),
        ],
      ),
    );
  }

  String getFullAddress(){
    return "${houseController.text.trim()}, "
        "${barangayController.text.trim()}, "
        "${cityController.text.trim()}, "
        "${provinceController.text.trim()}, "
        "${postalController.text.trim()}";
  }

  Future<void> saveChanges() async {
    await FirebaseFirestore.instance
        .collection("user")
        .doc(widget.uid)
        .update({
      "username": usernameController.text,
      "fullname": nameController.text,
      "email": emailController.text,
      "phone": phoneController.text,
      "address": getFullAddress(),
      "profileimage": profileImage,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Saved successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Edit Profile",
            style: TextStyle(color: Colors.white)),
      ),

      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("user")
            .doc(widget.uid)
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data =
              snapshot.data!.data() as Map<String, dynamic>? ?? {};

          // 🔥 INIT ONLY ONCE (IMPORTANT)
          if (!controllersInitialized) {

            usernameController.text = data["username"] ?? "";
            nameController.text = data["fullname"] ?? "";
            emailController.text = data["email"] ?? "";
            phoneController.text = data["phone"] ?? "";

            profileImage = data["profileimage"] ?? "";

            String address = data["address"] ?? "";
            List parts = address.split(",");

            if (parts.length >= 5) {
              houseController.text = parts[0].trim();
              barangayController.text = parts[1].trim();
              cityController.text = parts[2].trim();
              provinceController.text = parts[3].trim();
              postalController.text = parts[4].trim();
            }

            controllersInitialized = true;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [

                GestureDetector(
                  onTap: chooseImageSource,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: profileImage.isNotEmpty
                        ? MemoryImage(base64Decode(profileImage))
                        : null,
                    child: profileImage.isEmpty
                        ? const Icon(Icons.person)
                        : null,
                  ),
                ),

                const SizedBox(height: 20),

                field("Username", usernameController),
                field("Full Name", nameController),
                field("Email", emailController),
                field("Phone", phoneController),

                const SizedBox(height: 10),
                const Text("Address",
                    style: TextStyle(fontWeight: FontWeight.bold)),

                field("House / Street", houseController),
                field("Barangay", barangayController),
                field("City", cityController),
                field("Province", provinceController),
                field("Postal Code", postalController),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Save Changes"),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget field(String label, TextEditingController controller){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        TextField(controller: controller),
        const SizedBox(height: 10),
      ],
    );
  }
}