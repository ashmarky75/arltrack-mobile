import 'dart:async'; // ✅ ADD THIS
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 🔥 IMPORT PAGES
import 'editProfilePage.dart';
import 'tandcPage.dart';
import 'helpPage.dart';
import 'loginPage.dart';

class ProfilePage extends StatefulWidget {
  final String uid;

  const ProfilePage({super.key, required this.uid});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  String name = "";
  String email = "";
  String phone = "";
  String profileImage = "";

  bool isLoading = true;

  int totalTrips = 0;
  int activeTrips = 0;
  double rating = 0;

  Timer? _timer; // ✅ TIMER

  @override
  void initState() {
    super.initState();
    loadUser();
    loadStats();

    // ✅ AUTO REFRESH EVERY SECOND
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        loadUser();
        loadStats();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // ✅ para walang memory leak
    super.dispose();
  }

  // ================= LOAD USER =================
  Future<void> loadUser() async {
    final doc = await FirebaseFirestore.instance
        .collection("user")
        .doc(widget.uid)
        .get();

    if (!mounted) return;

    if (doc.exists) {
      final data = doc.data()!;

      setState(() {
        name = data["fullname"] ?? "User";
        email = data["email"] ?? "";
        phone = data["phone"] ?? "";
        profileImage = data["profileimage"] ?? "";
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  // ================= LOAD STATS =================
  Future<void> loadStats() async {
    try {
      final bookingSnapshot = await FirebaseFirestore.instance
          .collection("booking")
          .where("uid", isEqualTo: widget.uid)
          .get();

      int total = bookingSnapshot.docs.length;
      int active = 0;

      for (var doc in bookingSnapshot.docs) {
        String status = doc["status"] ?? "";
        if (status != "cancelled" && status != "completed") {
          active++;
        }
      }

      final reviewSnapshot = await FirebaseFirestore.instance
          .collection("reviews")
          .where("userid", isEqualTo: widget.uid)
          .get();

      double totalRating = 0;

      for (var doc in reviewSnapshot.docs) {
        totalRating += (doc["rating"] ?? 0).toDouble();
      }

      double avg = 0;
      if (reviewSnapshot.docs.isNotEmpty) {
        avg = totalRating / reviewSnapshot.docs.length;
      }

      if (!mounted) return;

      setState(() {
        totalTrips = total;
        activeTrips = active;
        rating = avg;
      });

    } catch (e) {
      debugPrint("STATS ERROR: $e");
    }
  }

  // ================= PICK IMAGE =================
  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);

      if (picked == null) return;

      File file = File(picked.path);
      final bytes = await file.readAsBytes();

      img.Image? original = img.decodeImage(bytes);
      if (original == null) return;

      img.Image resized = img.copyResize(original, width: 250);
      List<int> compressed = img.encodeJpg(resized, quality: 70);

      String base64Image = base64Encode(compressed);

      await FirebaseFirestore.instance
          .collection("user")
          .doc(widget.uid)
          .update({
        "profileimage": base64Image,
      });

      if (!mounted) return;

      setState(() {
        profileImage = base64Image;
      });

    } catch (e) {
      debugPrint("IMAGE ERROR: $e");
    }
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[200],

      body: Column(
        children: [

          // ================= HEADER =================
          Container(
            height: 220,
            width: double.infinity,
            color: const Color(0xFF1F5A6E),

            child: Padding(
              padding: const EdgeInsets.only(top: 50, left: 20),

              child: Row(
                children: [

                  GestureDetector(
                    onTap: pickImage,
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white,
                      child: profileImage.isNotEmpty
                          ? ClipOval(
                        child: Image.memory(
                          base64Decode(profileImage),
                          fit: BoxFit.cover,
                          width: 80,
                          height: 80,
                        ),
                      )
                          : const Icon(Icons.person, size: 40),
                    ),
                  ),

                  const SizedBox(width: 20),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold)),
                      Text(email,
                          style: const TextStyle(color: Colors.white70)),
                      Text(phone,
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  )
                ],
              ),
            ),
          ),

          // ================= BODY =================
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      statBox(totalTrips.toString(), "Trips"),
                      statBox(rating.toStringAsFixed(1), "Rating"),
                      statBox(activeTrips.toString(), "Active"),
                    ],
                  ),

                  const SizedBox(height: 20),

                  menuButton(Icons.person, "Edit Profile", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EditProfilePage(uid: widget.uid),
                      ),
                    );
                  }),

                  menuButton(Icons.description, "Terms and Conditions", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            TandCPage(uid: widget.uid),
                      ),
                    );
                  }),

                  menuButton(Icons.help, "Help and Support", () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            HelpAndSupportPage(uid: widget.uid),
                      ),
                    );
                  }),

                  const SizedBox(height: 30),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 80, vertical: 15),
                    ),
                    onPressed: logout,
                    child: const Text("Log Out"),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget statBox(String value, String label){
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.blue[100],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
          Text(label),
        ],
      ),
    );
  }

  Widget menuButton(IconData icon, String text, VoidCallback onTap){
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blue),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: Colors.blue),
                  const SizedBox(width: 10),
                  Text(text),
                ],
              ),
              const Icon(Icons.arrow_forward_ios, size: 16)
            ],
          ),
        ),
      ),
    );
  }
}