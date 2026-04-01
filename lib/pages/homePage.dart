import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bookPage.dart';
import 'viewDetailsCar.dart';
import 'loginPage.dart'; // Para sa logout

class HomePage extends StatelessWidget {
  final String uid;

  const HomePage({super.key, required this.uid});

  // Logout function: tatanggalin ang saved state at babalik sa LoginPage
  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('uid');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: Colors.white,

      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("user")
            .doc(uid)
            .snapshots(),
        builder: (context, userSnapshot) {

          if (!userSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData =
              userSnapshot.data!.data() as Map<String, dynamic>? ?? {};

          final displayName =
          (userData["username"] != null &&
              userData["username"].toString().isNotEmpty)
              ? userData["username"]
              : (userData["fullname"] ?? "User");

          final profileImage = userData["profileimage"] ?? "";

          return Column(
            children: [

              // ================= HEADER =================
              Container(
                height: 220,
                width: double.infinity,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(
                        "https://images.unsplash.com/photo-1503376780353-7e6692767b70"),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  color: Colors.black.withOpacity(0.5),
                  padding:
                  const EdgeInsets.only(top: 60, left: 20, right: 20),
                  child: Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [

                      Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          const Text("Hello,",
                              style: TextStyle(
                                  color: Colors.white70)),
                          Text(
                            displayName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            "Ready for your next destination?",
                            style:
                            TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),

                      Column(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.transparent,
                            child: ClipOval(
                              child: profileImage.isNotEmpty
                                  ? Image.memory(
                                base64Decode(profileImage),
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              )
                                  : Container(
                                width: 60,
                                height: 60,
                                color: Colors.grey.shade300,
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.black,
                                  size: 30,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          GestureDetector(
                            onTap: () => logout(context),
                            child: const Text(
                              "Logout",
                              style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  decoration: TextDecoration.underline),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ================= CONTENT =================
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('cars')
                      .snapshots(),
                  builder: (context, snapshot) {

                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData ||
                        snapshot.data!.docs.isEmpty) {
                      return const Center(
                          child: Text("No cars available"));
                    }

                    // Filter only active cars
                    final activeCars = snapshot.data!.docs.where((doc) {
                      final carData = doc.data() as Map<String, dynamic>;
                      return (carData["status"] ?? "") == "active";
                    }).toList();

                    if (activeCars.isEmpty) {
                      return const Center(
                          child: Text("No cars available"));
                    }

                    return ListView.builder(
                      itemCount: activeCars.length,
                      itemBuilder: (context, index) {

                        final carDoc = activeCars[index];
                        final car =
                            carDoc.data() as Map<String, dynamic>;
                        final carId = carDoc.id;

                        final brand = car["brand"] ?? "";
                        final model = car["model"] ?? "";
                        final price = car["price"] ?? 0;
                        final transmission =
                            car["transmission"] ?? "";
                        final capacity =
                            car["seatingcapacity"] ?? 0;
                        final description =
                            car["shortdescription"] ?? "";
                        final frontImage =
                            car["frontimage"] ?? "";

                        return Padding(
                          padding: const EdgeInsets.all(12),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [

                                ClipRRect(
                                  borderRadius:
                                  const BorderRadius.vertical(
                                      top: Radius.circular(20)),
                                  child: frontImage != ""
                                      ? Image.network(
                                    frontImage,
                                    height: 180,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        Container(height: 180, color: Colors.grey),
                                  )
                                      : Container(
                                      height: 180,
                                      color: Colors.grey),
                                ),

                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    children: [

                                      Text(
                                        "$brand $model",
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 10),

                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                        children: [
                                          detailChip(Icons.person, "$capacity pax"),
                                          detailChip(Icons.settings, transmission),
                                          detailChip(Icons.money, "₱$price"),
                                        ],
                                      ),

                                      const SizedBox(height: 10),

                                      Text(
                                        description,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                            color: Colors.black54),
                                      ),

                                      const SizedBox(height: 12),

                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                        children: [

                                          ElevatedButton(
                                            onPressed: () {
                                              ViewDetailsCar.show(
                                                context,
                                                carId: carId,
                                                userId: uid,
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.grey,
                                            ),
                                            child: const Text("View"),
                                          ),

                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => BookPage(
                                                    carId: carId,
                                                    userId: uid,
                                                  ),
                                                ),
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.black,
                                            ),
                                            child: const Text(
                                              "Book",
                                              style: TextStyle(color: Colors.white),
                                            ),
                                          ),

                                        ],
                                      )

                                    ],
                                  ),
                                )

                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

            ],
          );
        },
      ),
    );
  }

  Widget detailChip(IconData icon, String text){
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}