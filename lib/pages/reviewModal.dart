
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModal extends StatefulWidget {
  final Map<String, dynamic> data;

  const ReviewModal({
    super.key,
    required this.data,
  });

  @override
  State<ReviewModal> createState() => _ReviewModalState();
}

class _ReviewModalState extends State<ReviewModal> {

  int rating = 0;
  final TextEditingController commentController = TextEditingController();

  // ================= DATE FORMAT =================
  String formatRange(DateTime? start, DateTime? end) {
    if (start == null || end == null) return "";

    const months = [
      "",
      "January","February","March","April","May","June",
      "July","August","September","October","November","December"
    ];

    return "${months[start.month]} ${start.day}-${end.day}, ${start.year}";
  }

  @override
  Widget build(BuildContext context) {

    final carName = widget.data["carname"] ?? "Car";
    final carId = widget.data["carid"] ?? "";
    final userId = widget.data["uid"] ?? "";
    final bookingId = widget.data["bookingid"] ?? "";

    final username = widget.data["username"] ?? "";
    final userimage = widget.data["userimage"] ?? "";

    final image = (widget.data["carimages"] != null &&
            widget.data["carimages"].toString().isNotEmpty)
        ? widget.data["carimages"][0]
        : "";

    DateTime? start;
    DateTime? end;

    if (widget.data["startdatetime"] is Timestamp) {
      start = widget.data["startdatetime"].toDate();
    }

    if (widget.data["enddatetime"] is Timestamp) {
      end = widget.data["enddatetime"].toDate();
    }

    final dateText = formatRange(start, end);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Colors.blue, width: 2),
      ),
      child: Container(
        padding: const EdgeInsets.all(15),
        child: Stack(
          children: [

            Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                if (image != "")
                  Image.network(
                    image,
                    height: 100,
                    fit: BoxFit.contain,
                  ),

                const SizedBox(height: 10),

                Text(
                  carName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  dateText,
                  style: const TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 15),

                const Text(
                  "How was your experience?",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                // ⭐ STARS
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          rating = index + 1;
                        });
                      },
                      child: Icon(
                        Icons.star,
                        size: 32,
                        color: index < rating
                            ? Colors.amber
                            : Colors.grey[300],
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 5),

                const Text(
                  "Tap a star to rate",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),

                const SizedBox(height: 15),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Leave a comment (Optional)",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 5),

                TextField(
                  controller: commentController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Write your review here...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ✅ RATE BUTTON
                SizedBox(
                  width: 150,
                  child: ElevatedButton(
                    onPressed: () => submitReview(
                      userId,
                      username,
                      userimage,
                      carId,
                      bookingId,
                      carName,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      "Rate",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),

            Positioned(
              right: 0,
              top: 0,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.red,
                  child: Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // ================= SAVE =================
  void submitReview(
    String userId,
    String username,
    String userimage,
    String carId,
    String bookingId,
    String carName,
  ) async {

    if (rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select rating")),
      );
      return;
    }

    final docRef =
        FirebaseFirestore.instance.collection("reviews").doc();

    final reviewId = docRef.id;

    // 🔥 SAVE TO REVIEWS
    await docRef.set({
      "reviewid": reviewId,
      "userid": userId,
      "username": username,
      "userimage": userimage,

      "carid": carId,
      "bookingid": bookingId,
      "carname": carName,

      "rating": rating,
      "comment": commentController.text,

      "createdat": Timestamp.now(),
    });

    // 🔥 UPDATE BOOKING
    final snapshot = await FirebaseFirestore.instance
        .collection("booking")
        .where("bookingid", isEqualTo: bookingId)
        .get();

    for (var doc in snapshot.docs) {
      await doc.reference.update({
        "isreviewed": true,
      });
    }

    Navigator.pop(context);
  }
}

