import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'mainScreen.dart';

class CancelModal extends StatefulWidget {
  final String bookingId;

  const CancelModal({super.key, required this.bookingId});

  @override
  State<CancelModal> createState() => _CancelModalState();
}

class _CancelModalState extends State<CancelModal> {
  Duration timeLeft = Duration.zero;
  DateTime? startDate;

  String carId = "";
  String userId = "";

  Timer? countdownTimer;
  StreamSubscription? bookingSub;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    listenBooking(); // 🔥 wait muna sa firestore bago timer
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    bookingSub?.cancel();
    super.dispose();
  }

  // ================= 🔥 REALTIME FETCH =================
  void listenBooking() {
    bookingSub = FirebaseFirestore.instance
        .collection('booking')
        .doc(widget.bookingId)
        .snapshots()
        .listen((doc) {

      if (doc.exists) {
        final data = doc.data()!;
        final ts = data['startdatetime'] as Timestamp?;

        if (ts != null) {
          startDate = ts.toDate();
          carId = data["carid"] ?? "";
          userId = data["uid"] ?? "";

          // 🔥 start timer ONLY kapag may data na
          startCountdownTimer();

          // 🔥 initial compute
          calculateTime();

          setState(() {});
        }
      }
    });
  }

  // ================= TIMER =================
  void startCountdownTimer() {
    countdownTimer?.cancel(); // 🔥 avoid duplicate timers

    countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || startDate == null) return;

      calculateTime();
      setState(() {});
    });
  }

  void calculateTime() {
    if (startDate == null) return;

    final now = DateTime.now();
    final diff = startDate!.difference(now);

    timeLeft = diff.isNegative ? Duration.zero : diff;
  }

  // 🔹 FORMAT → HOURS + MINUTES
  String formatHours(Duration d) {
    final totalHours = d.inHours;
    final minutes = d.inMinutes % 60;

    if (d.inSeconds <= 0) {
      return "Pickup time reached";
    }

    return "$totalHours hours ${minutes} mins";
  }

  @override
  Widget build(BuildContext context) {
    bool isRefundable = timeLeft.inHours > 48;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blueGrey, width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // ❌ Close button
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const CircleAvatar(
                  backgroundColor: Colors.red,
                  child: Icon(Icons.close, color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Image.network(
              "https://via.placeholder.com/150",
              height: 100,
              errorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  'assets/logo.png',
                  height: 100,
                );
              },
            ),

            const SizedBox(height: 10),

            const Text(
              "Are you sure?",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            // 🔥 COUNTDOWN DISPLAY
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                startDate == null
                    ? "Loading..."
                    : timeLeft.inSeconds > 0
                        ? "${formatHours(timeLeft)} until pickup"
                        : "Pickup time reached",
                style: const TextStyle(fontSize: 14),
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              "You are about to cancel your booking.",
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 15),

            // INFO BOX
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isRefundable
                          ? "More than 48 hours before pickup = full refund."
                          : "Less than 48 hours = not refundable.",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // WARNING BOX
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning, color: Colors.red),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Within 48 hours = deposit forfeited.",
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // BUTTONS
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MainScreen(
                            uid: userId,
                            initialIndex: 0,
                          ),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text("Reschedule"),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                            setState(() => isLoading = true);

                            await FirebaseFirestore.instance
                                .collection('booking')
                                .doc(widget.bookingId)
                                .update({"status": "cancelled"});

                            setState(() => isLoading = false);
                            Navigator.pop(context);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : const Text("Confirm"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}