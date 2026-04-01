import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'reviewModal.dart';

class AlertsPage extends StatefulWidget {
  final String uid;

  const AlertsPage({super.key, required this.uid});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {

  Future<QuerySnapshot>? futureData;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() {
    futureData = FirebaseFirestore.instance
        .collection("booking")
        .where("uid", isEqualTo: widget.uid)
        .orderBy("startdatetime", descending: true)
        .get();
  }

  // ================= DELETE ONE =================
  Future<void> deleteNotif(String docId) async {
    await FirebaseFirestore.instance
        .collection("booking")
        .doc(docId)
        .update({"hidden": true});

    setState(() {
      loadData();
    });
  }

  // ================= DELETE ALL =================
  Future<void> deleteAll(List<QueryDocumentSnapshot> docs) async {
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;

      final status = (data["status"] ?? "").toString().toLowerCase();
      final isReviewed = data["isreviewed"] ?? false;

      if (status == "completed" && isReviewed == false) continue;

      await FirebaseFirestore.instance
          .collection("booking")
          .doc(doc.id)
          .update({"hidden": true});
    }

    setState(() {
      loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],

      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,

        actions: [
          TextButton(
            onPressed: () async {
              final confirm = await showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Remove All"),
                  content: const Text(
                      "Do you want to remove all notifications?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text("Confirm"),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                final snapshot = await FirebaseFirestore.instance
                    .collection("booking")
                    .where("uid", isEqualTo: widget.uid)
                    .get();

                await deleteAll(snapshot.docs);
              }
            },
            child: const Text(
              "Remove All",
              style: TextStyle(color: Colors.red),
            ),
          )
        ],
      ),

      body: FutureBuilder<QuerySnapshot>(
        future: futureData,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No notifications"));
          }

          final docs = snapshot.data!.docs;

          List<Widget> newList = [];
          List<Widget> earlierList = [];
          List<Widget> lastWeekList = [];

          for (var doc in docs) {

            final data = doc.data() as Map<String, dynamic>;

            if (data["hidden"] == true) continue;

            final status =
                (data["status"] ?? "").toString().toLowerCase();
            final isReviewed = data["isreviewed"] ?? false;

            DateTime? startDate;
            DateTime? endDate;

            if (data["startdatetime"] is Timestamp) {
              startDate = data["startdatetime"].toDate();
            }

            if (data["enddatetime"] is Timestamp) {
              endDate = data["enddatetime"].toDate();
            }

            if (endDate != null) {
              final diffDays =
                  DateTime.now().difference(endDate).inDays;

              if (diffDays > 30) continue;
            }

            String car = data["carname"] ?? "Car";
            String dateText = formatRange(startDate, endDate);

            Widget? card;

            // REMINDER
            if (startDate != null) {
              final diffHours =
                  startDate.difference(DateTime.now()).inHours;

              if ((diffHours <= 24 && diffHours > 0) &&
                  (status == "pending" || status == "approved")) {

                card = buildCard(
                  docId: doc.id,
                  icon: Icons.warning,
                  title: "Reminder",
                  subtitle: diffHours <= 1
                      ? "Your trip starts soon! ($dateText)"
                      : "Your trip starts tomorrow! ($dateText)",
                  canDelete: true,
                );
              }
            }

            // CONFIRMED
            if (status == "approved") {
              card = buildCard(
                docId: doc.id,
                icon: Icons.check,
                title: "Booking Confirmed",
                subtitle: "$car - $dateText",
                canDelete: true,
              );
            }

            // RATE
            if (status == "completed" && isReviewed == false) {
              card = GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => ReviewModal(data: data),
                  );
                },
                child: buildCard(
                  docId: doc.id,
                  icon: Icons.star,
                  title: "Rate your Experience",
                  subtitle: "How was your trip? ($dateText)",
                  canDelete: false,
                ),
              );
            }

            // COMPLETED
            if (status == "completed") {
              card = buildCard(
                docId: doc.id,
                icon: Icons.bookmark,
                title: "Booking Completed",
                subtitle: "$car - $dateText",
                canDelete: true,
              );
            }

            if (card == null) continue;

            DateTime baseDate = startDate ?? DateTime.now();
            int diffDays = DateTime.now().difference(baseDate).inDays;

            if (diffDays <= 1) {
              newList.add(card);
            } else if (diffDays <= 7) {
              earlierList.add(card);
            } else {
              lastWeekList.add(card);
            }
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                loadData();
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: ListView(
                children: [

                  if (newList.isNotEmpty) ...[
                    const Text("New",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    ...newList,
                    const SizedBox(height: 20),
                  ],

                  if (earlierList.isNotEmpty) ...[
                    const Text("Earlier",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    ...earlierList,
                    const SizedBox(height: 20),
                  ],

                  if (lastWeekList.isNotEmpty) ...[
                    const Text("Last Week",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    ...lastWeekList,
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ================= DATE FORMAT =================
  String formatRange(DateTime? start, DateTime? end) {
    if (start == null || end == null) return "";

    const months = [
      "",
      "January","February","March","April","May","June",
      "July","August","September","October","November","December"
    ];

    String formatTime(DateTime d) {
      int hour = d.hour;
      String period = hour >= 12 ? "PM" : "AM";

      hour = hour % 12;
      if (hour == 0) hour = 12;

      String minute = d.minute.toString().padLeft(2, '0');

      return "$hour:$minute $period";
    }

    String startText =
        "${months[start.month]} ${start.day}, ${start.year} | ${formatTime(start)}";

    String endText =
        "${months[end.month]} ${end.day}, ${end.year} | ${formatTime(end)}";

    return "$startText - $endText";
  }

  // ================= CARD =================
  Widget buildCard({
    required String docId,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool canDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.blueGrey),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.black),
          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold)),
                Text(subtitle,
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),

          if (canDelete)
            GestureDetector(
              onTap: () => deleteNotif(docId),
              child: const Icon(Icons.close, color: Colors.red),
            ),
        ],
      ),
    );
  }
}