import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'bookPage.dart'; // 🔥 IMPORTANT

class RebookModal extends StatelessWidget {
  final Map<String, dynamic> data;

  const RebookModal({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final image = data["carimage"] ?? "";

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.blue, width: 2),
        ),

        child: Stack(
          children: [

            Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                // ================= IMAGE =================
                if (image.toString().isNotEmpty)
                  Image.network(
                    image,
                    height: 100,
                    fit: BoxFit.contain,
                    errorBuilder: (c, e, s) =>
                        const Icon(Icons.car_rental, size: 80),
                  ),

                const SizedBox(height: 10),

                // ================= TABLE =================
                tableRow("Vehicle Model", data["carname"]),
                tableRow("Seating Capacity", data["capacity"]),
                tableRow("Transmission", data["transmission"]),
                tableRow("Fuel Type", data["fueltype"]),

                const SizedBox(height: 8),

                // ================= NOTE =================
                const Text(
                  "Note: Please bring your Driver’s License or 2 Valid IDs upon pickup.",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.red,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 10),

                // ================= PAYMENT =================
                infoRow("Mode of Payment", data["paymentmethod"]),
                infoRow("Rental Fee", "₱ ${data["rentalfee"] ?? 0}"),
                infoRow("Deposit Fee", "₱ ${data["deposit"] ?? 0}"),
                infoRow("Service Fee", "₱ ${data["servicefee"] ?? 0}"),
                infoRow(
                  "Total",
                  "₱ ${data["totalprice"] ?? 0}",
                  isTotal: true,
                ),

                const SizedBox(height: 15),

                // ================= REBOOK BUTTON =================
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {

                      // 🔥 CLOSE MODAL
                      Navigator.pop(context);

                      // 🔥 GO TO BOOK PAGE (FIXED)
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookPage(
                            carId: data["carid"] ?? "",
                            userId: data["uid"] ?? "",
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.all(12),
                    ),
                    child: const Text(
                      "Rebook",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
              ],
            ),

            // ================= CLOSE BUTTON =================
            Positioned(
              right: 0,
              top: 0,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.red,
                  child: Icon(Icons.close,
                      size: 16, color: Colors.white),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // ================= TABLE =================
  Widget tableRow(String title, dynamic value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
              color: Colors.grey[200],
              child: Text(title),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Text(value?.toString() ?? "-"),
            ),
          ),
        ],
      ),
    );
  }

  // ================= INFO =================
  Widget infoRow(String title, dynamic value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          Text(
            value?.toString() ?? "-",
            style: TextStyle(
              fontWeight:
                  isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.red : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}