import 'dart:async';
import 'package:flutter/material.dart';
import 'paymentPage.dart';

class ReviewBookedPage extends StatefulWidget {
  final String carId;
  final String userId;
  final Map<String, dynamic> carData;
  final DateTime start;
  final DateTime end;
  final String location;
  final int total;

  const ReviewBookedPage({
    super.key,
    required this.carId,
    required this.userId,
    required this.carData,
    required this.start,
    required this.end,
    required this.location,
    required this.total,
  });

  @override
  State<ReviewBookedPage> createState() => _ReviewBookedPageState();
}

class _ReviewBookedPageState extends State<ReviewBookedPage> {

  Timer? timer;

  @override
  void initState() {
    super.initState();

    // 🔥 AUTO REFRESH EVERY SECOND
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  // ================= DAYS =================
  int getDays() {
    DateTime startDate =
        DateTime(widget.start.year, widget.start.month, widget.start.day);

    DateTime endDate =
        DateTime(widget.end.year, widget.end.month, widget.end.day);

    int days = endDate.difference(startDate).inDays + 1;

    if (days <= 0) days = 1;

    return days;
  }

  // ================= FEES =================
  int getRentalFee() => widget.total;

  int getDeposit() => 1000;

  int getServiceFee() {
    final base = getRentalFee() + getDeposit();
    return (base * 0.05).round();
  }

  // 🔥 EXTRA LOCATION FEE
  int getExtraFee() {
    final loc = widget.location.toLowerCase().trim();

    if (loc.isEmpty || loc.length < 3) return 500;

    if (loc.contains("bulacan") || loc.contains("manila")) {
      return 0;
    }

    return 500;
  }

  int getFinalTotal() {
    return getRentalFee() +
        getDeposit() +
        getServiceFee() +
        getExtraFee();
  }

  // ================= NAV =================
  void goToPayment(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          carId: widget.carId,
          userId: widget.userId,
          carData: widget.carData,
          start: formatDate(widget.start),
          end: formatDate(widget.end),
          location: widget.location,
          days: getDays(),
          rentalFee: getRentalFee(),
          deposit: getDeposit(),
          serviceFee: getServiceFee(),
          total: getFinalTotal(),
        ),
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final image = widget.carData["frontimage"] ?? "";

    return Scaffold(
      backgroundColor: Colors.grey[300],

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Review Booking",
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [

              // IMAGE
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
                child: image != ""
                    ? Image.network(
                        image,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        height: 220,
                        color: Colors.grey,
                        child: const Center(child: Text("No Image")),
                      ),
              ),

              const SizedBox(height: 15),

              Container(
                margin: const EdgeInsets.all(15),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [

                    // CHIPS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        chip("${widget.carData["seatingcapacity"] ?? 0} Seater"),
                        chip(widget.carData["transmission"] ?? "N/A"),
                        chip(widget.carData["fueltype"] ?? "N/A"),
                        chip("FWD"),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // DETAILS
                    boxItem("Location", widget.location),
                    boxItem("Start", formatDate(widget.start)),
                    boxItem("End", formatDate(widget.end)),
                    boxItem(
                      "Duration",
                      "${getDays()} ${getDays() == 1 ? "day" : "days"}",
                    ),

                    const SizedBox(height: 15),

                    // FEES
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          feeRow("Rental Fee", getRentalFee()),
                          feeRow("Deposit", getDeposit()),
                          feeRow("Service Fee (5%)", getServiceFee()),
                          feeRow("Extra Fee", getExtraFee()),
                          const Divider(),
                          feeRow("Total", getFinalTotal(), isTotal: true),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => goToPayment(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.all(15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          "Proceed to Payment →",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // ================= COMPONENTS =================

  Widget chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text),
    );
  }

  Widget boxItem(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          Text(value),
        ],
      ),
    );
  }

  Widget feeRow(String title, int amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          Text(
            "₱$amount.00",
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  String formatDate(DateTime d) {
    return "${d.month}/${d.day}/${d.year} ${d.hour}:${d.minute.toString().padLeft(2, '0')}";
  }
}