import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

import 'confirmationPage.dart';

class PaymentPage extends StatefulWidget {
  final String carId;
  final String userId;
  final Map<String, dynamic> carData;

  final String start;
  final String end;
  final String location;

  final int days;
  final int rentalFee;

  final int total;
  final int deposit;
  final int serviceFee;

  const PaymentPage({
    super.key,
    required this.carId,
    required this.userId,
    required this.carData,
    required this.start,
    required this.end,
    required this.location,
    required this.days,
    required this.rentalFee,
    required this.total,
    required this.deposit,
    required this.serviceFee,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {

  String paymentMethod = "gcash";
  String paymentType = "deposit";

  final TextEditingController refController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  File? paymentImage;

  // ================= IMAGE =================
  Future pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        paymentImage = File(picked.path);
      });
    }
  }

  // ================= PARSE =================
  DateTime parseDate(String input) {
    try {
      return DateTime.parse(input);
    } catch (e) {
      return DateTime.now();
    }
  }

  // ================= SAVE =================
  Future<String> saveBooking(int amountToPay) async {

    final bookingRef =
        FirebaseFirestore.instance.collection("booking").doc();

    final bookingId = bookingRef.id;

    DateTime startDate = parseDate(widget.start);
    DateTime endDate = parseDate(widget.end);

    String carName =
        "${widget.carData["brand"] ?? ""} ${widget.carData["model"] ?? ""} ${widget.carData["year"] ?? ""}";

    // ===== BOOKING SAVE =====
    await bookingRef.set({
      "bookingid": bookingId,
      "carid": widget.carId,
      "uid": widget.userId,

      "carname": carName,
      "carimage": widget.carData["frontimage"] ?? "",

      "startdatetime": Timestamp.fromDate(startDate),
      "enddatetime": Timestamp.fromDate(endDate),

      "location": widget.location,
      "totaldays": widget.days,

      // 🔥 FEES
      "rentalfee": widget.rentalFee,
      "servicefee": widget.serviceFee,
      "deposit": widget.deposit,

      "totalprice": widget.total,

      // 🔥 FINAL STATUS (SIMPLE LANG)
      "status": "pending",
      "paymentstatus": "pending",

      "notes": notesController.text,
      "notesAdmin": "",

      "isreviewed": false,

      "createdat": Timestamp.now(),
    });

    // ===== PAYMENT SAVE =====
    final paymentRef =
        FirebaseFirestore.instance.collection("payments").doc();

    await paymentRef.set({
      "paymentid": paymentRef.id,
      "bookingid": bookingId,
      "uid": widget.userId,

      "method": paymentMethod,
      "type": paymentType,

      "amount": amountToPay,

      "refnum": paymentMethod == "cash" ? "" : refController.text,
      "image": paymentMethod == "cash"
          ? ""
          : (paymentImage != null ? paymentImage!.path : ""),

      // 🔥 SIMPLE DIN
      "status": "pending",

      "createdat": Timestamp.now(),
    });

    return bookingId;
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.carData["frontimage"] ?? "";

    int amountToPay = widget.deposit;

    if (paymentType == "full") {
      amountToPay = widget.total;
    } else if (paymentType == "down") {
      amountToPay = (widget.total * 0.5).toInt();
    }

    return Scaffold(
      backgroundColor: Colors.grey[200],

      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Payment",
            style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [

            Image.network(
              image,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),

            Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  row("Pickup", widget.location),
                  row("Start", widget.start),
                  row("End", widget.end),
                  row("Days", "${widget.days}"),

                  const SizedBox(height: 10),

                  row("Rental Fee", "₱${widget.rentalFee}"),
                  row("Service Fee", "₱${widget.serviceFee}"),
                  row("Deposit", "₱${widget.deposit}"),

                  const SizedBox(height: 15),

                  const Text("Payment Type"),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      typeBtn("Deposit", "deposit"),
                      typeBtn("Full", "full"),
                      typeBtn("Down", "down"),
                    ],
                  ),

                  const SizedBox(height: 15),

                  const Text("Payment Method"),

                  method("GCash", "gcash"),
                  method("Maya", "maya"),
                  method("Cash", "cash"),

                  const SizedBox(height: 15),

                  if (paymentMethod != "cash") ...[
                    TextField(
                      controller: refController,
                      decoration: const InputDecoration(
                        hintText: "Reference Number",
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: pickImage,
                      child: Container(
                        height: 120,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                        ),
                        child: paymentImage == null
                            ? const Center(child: Text("Upload Screenshot"))
                            : Image.file(paymentImage!, fit: BoxFit.cover),
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),

                  TextField(
                    controller: notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: "Notes",
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    "Amount: ₱$amountToPay",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: () async {

                      if (paymentMethod != "cash") {
                        if (refController.text.isEmpty || paymentImage == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Complete payment details")),
                          );
                          return;
                        }
                      }

                      final bookingId =
                          await saveBooking(amountToPay);

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ConfirmationPage(
                            userId: widget.userId,
                            carName: widget.carData["brand"] ?? "Car",
                            referenceNo: bookingId,
                            pickup: widget.location,
                            returnDate: widget.end,
                            total: amountToPay,
                          ),
                        ),
                      );
                    },
                    child: const Text("Confirm Payment"),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget row(String t, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(t)),
          Text(v),
        ],
      ),
    );
  }

  Widget typeBtn(String title, String val) {
    final selected = paymentType == val;

    return GestureDetector(
      onTap: () => setState(() => paymentType = val),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? Colors.blue : Colors.grey,
          ),
        ),
        child: Text(title),
      ),
    );
  }

  Widget method(String title, String val) {
    final selected = paymentMethod == val;

    return GestureDetector(
      onTap: () => setState(() => paymentMethod = val),
      child: Container(
        margin: const EdgeInsets.only(top: 5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? Colors.blue : Colors.grey,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: Colors.blue,
            ),
            const SizedBox(width: 10),
            Text(title),
          ],
        ),
      ),
    );
  }
}