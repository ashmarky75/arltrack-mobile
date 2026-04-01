import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'mainScreen.dart';

class ViewDetailsCar {

  static Future<void> show(
    BuildContext context, {
    required String carId,
    required String userId,
  }) async {

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => _ViewDetailsCarModal(
        carId: carId,
        userId: userId,
      ),
    );
  }
}

class _ViewDetailsCarModal extends StatefulWidget {

  final String carId;
  final String userId;

  const _ViewDetailsCarModal({
    required this.carId,
    required this.userId,
  });

  @override
  State<_ViewDetailsCarModal> createState() => _ViewDetailsCarModalState();
}

class _ViewDetailsCarModalState extends State<_ViewDetailsCarModal> {

  Map<String, dynamic>? carData;
  bool isLoading = true;

  int totalBookings = 0;
  int totalReviews = 0;
  double avgRating = 0;

  @override
  void initState() {
    super.initState();

    loadCar();
    listenBookings();   // 🔥 REALTIME NA
    listenReviews();    // 🔥 REALTIME NA
  }

  // ================= CAR =================
  Future<void> loadCar() async {
    final doc = await FirebaseFirestore.instance
        .collection("cars")
        .doc(widget.carId)
        .get();

    if (doc.exists) {
      setState(() {
        carData = doc.data();
        isLoading = false;
      });
    }
  }

  // ================= 🔥 REALTIME BOOKINGS =================
  void listenBookings() {
    FirebaseFirestore.instance
        .collection("booking")
        .where("carid", isEqualTo: widget.carId)
        .snapshots()
        .listen((snapshot) {

      int count = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();

        // 🔥 HANDLE BOTH STRING OR ARRAY
        var statusData = data["status"];

        List statusList = [];

        if (statusData is List) {
          statusList = statusData;
        } else if (statusData is String) {
          statusList = [statusData];
        }

        // 🔥 COUNT ONLY VALID BOOKINGS
        if (statusList.contains("approved") ||
            statusList.contains("completed")) {
          count++;
        }
      }

      setState(() {
        totalBookings = count;
      });
    });
  }

  // ================= 🔥 REALTIME REVIEWS =================
  void listenReviews() {
    FirebaseFirestore.instance
        .collection("reviews")
        .where("carid", isEqualTo: widget.carId)
        .snapshots()
        .listen((snapshot) {

      int count = snapshot.docs.length;
      double total = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();

        total += (data["rating"] ?? 0).toDouble();
      }

      setState(() {
        totalReviews = count;
        avgRating = count == 0 ? 0 : total / count;
      });
    });
  }

  @override
  Widget build(BuildContext context){

    if (isLoading || carData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final car = carData!;

    String carName =
        "${car['brand']} ${car['model']} ${car['year']}";

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.black),
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.red,
                  child: Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Image.network(
              car['frontimage'] ?? "",
              height: 120,
            ),

            const SizedBox(height: 10),

            Text(
              carName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 10),

            tableRow("Seating", "${car['seatingcapacity']}"),
            tableRow("Transmission", car['transmission']),
            tableRow("Fuel", car['fueltype']),
            tableRow("Price", "₱${car['price']}"),

            const SizedBox(height: 10),

            tableRow("Total Bookings", "$totalBookings"),
            tableRow("Total Reviews", "$totalReviews"),

            const SizedBox(height: 10),

            Column(
              children: [

                Text(
                  "${avgRating.toStringAsFixed(1)} Rating",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 5),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return Icon(
                      Icons.star,
                      size: 20,
                      color: index < avgRating.round()
                          ? Colors.black
                          : Colors.grey.shade300,
                    );
                  }),
                ),
              ],
            ),

            const SizedBox(height: 10),

            const Text(
              "About this Car",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 5),

            Text(
              car['longdescription'] ?? "",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MainScreen(uid: widget.userId),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
              ),
              child: const Text("Okay"),
            ),

          ],
        ),
      ),
    );
  }

  Widget tableRow(String title, String value){
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}