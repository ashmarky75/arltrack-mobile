import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'viewReservationModal.dart';
import 'rebookModal.dart';
import 'cancelModal.dart';

class ViewReservationPage extends StatefulWidget {
  final String uid;

  const ViewReservationPage({
    super.key,
    required this.uid,
  });

  @override
  State<ViewReservationPage> createState() =>
      _ViewReservationPageState();
}

class _ViewReservationPageState
    extends State<ViewReservationPage> {

  String tab = "upcoming";

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        const SizedBox(height: 10),

        // ================= TOGGLE =================
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              toggleBtn("Upcoming", "upcoming"),
              toggleBtn("History", "history"),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // ================= LIST =================
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('booking')
                .where('uid', isEqualTo: widget.uid)
                .snapshots(),
            builder: (context, snapshot) {

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs;

              final filtered = docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final status =
                    (data['status'] ?? "").toString().toLowerCase();

                if (tab == "upcoming") {
                  return status == "pending" ||
                      status == "approved" ||
                      status == "reserved";
                } else {
                  return status == "completed" ||
                      status == "cancelled";
                }
              }).toList();

              if (filtered.isEmpty) {
                return const Center(child: Text("No bookings"));
              }

              return ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final doc = filtered[index];
                  final data =
                      doc.data() as Map<String, dynamic>;

                  return bookingCard(data);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // ================= CARD =================
  Widget bookingCard(Map<String, dynamic> data) {

    // 🔥 FIX IMAGE (galing PaymentPage mo)
    String image = data["carimage"] ?? "";

    final status =
        (data["status"] ?? "").toString().toLowerCase();

    final bookingId = data["bookingid"] ?? "";

    bool isUpcoming = status == "pending" ||
        status == "approved" ||
        status == "reserved";

    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [

          Row(
            children: [

              image != ""
                  ? Image.network(image, width: 90)
                  : Container(
                      width: 90,
                      height: 70,
                      color: Colors.grey),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          data["carname"] ?? "Car",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                        statusChip(status),
                      ],
                    ),

                    Text(formatDate(data["startdatetime"])),

                    const SizedBox(height: 5),

                    Text(
                      "₱ ${data["totalprice"] ?? 0}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,
            children: [

              // 🔥 VIEW DETAILS
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ViewReservationModal(data: data),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                ),
                child: const Text("View Details",
                    style: TextStyle(color: Colors.black)),
              ),

              // 🔥 CANCEL
              if (isUpcoming)
                ElevatedButton(
                  onPressed: () {
                    showCancelModal(bookingId);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                  ),
                  child: const Text("Cancel",
                      style: TextStyle(color: Colors.white)),
                ),

              // 🔥 REBOOK
              if (!isUpcoming)
                ElevatedButton(
                  onPressed: () {
                    showRebookModal(data);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                  ),
                  child: const Text("Rebook",
                      style: TextStyle(color: Colors.white)),
                ),
            ],
          )
        ],
      ),
    );
  }

  // ================= CANCEL =================
  void showCancelModal(String bookingId) {
    showDialog(
      context: context,
      builder: (_) => CancelModal(
        bookingId: bookingId,
      ),
    );
  }

  // ================= REBOOK =================
  void showRebookModal(Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (_) => RebookModal(data: data),
    );
  }

  // ================= TOGGLE =================
  Widget toggleBtn(String title, String value) {
    final selected = tab == value;

    return GestureDetector(
      onTap: () {
        setState(() => tab = value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  // ================= DATE =================
  String formatDate(dynamic timestamp) {
    if (timestamp == null) return "";

    DateTime date;

    if (timestamp is Timestamp) {
      date = timestamp.toDate();
    } else {
      date = DateTime.tryParse(timestamp.toString()) ??
          DateTime.now();
    }

    return "${date.month}/${date.day}/${date.year}";
  }

  // ================= STATUS CHIP =================
  Widget statusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(fontSize: 10),
      ),
    );
  }
}