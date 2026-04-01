import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ViewReservationModal extends StatelessWidget {
  final Map<String, dynamic> data;

  const ViewReservationModal({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {

    final image = data["carimage"] ?? "";
    final carId = data["carid"] ?? "";

    return Dialog(
      backgroundColor: Colors.transparent,
      child: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection("cars")
            .doc(carId)
            .get(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final carData =
              snapshot.data!.data() as Map<String, dynamic>? ?? {};

          return Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),

            child: Stack(
              children: [

                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // ================= BOOKING ID =================
                    Text(
                      "Booking ID: ${data["bookingid"] ?? "-"}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // ================= IMAGE =================
                    if (image.toString().isNotEmpty)
                      Image.network(
                        image,
                        height: 120,
                        errorBuilder: (c, e, s) =>
                            const Icon(Icons.car_rental, size: 60),
                      ),

                    const SizedBox(height: 10),

                    // ================= TABLE (FROM CARS) =================
                    tableRow("Vehicle Model", data["carname"]),
                    tableRow("Seating Capacity",
                        carData["seatingcapacity"]),
                    tableRow("Transmission",
                        carData["transmission"]),
                    tableRow("Fuel Type",
                        carData["fueltype"]),

                    const SizedBox(height: 10),

                    // ================= NOTE =================
                    const Text(
                      "Note: Please bring your Driver’s License or 2 Valid IDs upon pickup.",
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.red,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // ================= PAYMENT =================
                    infoRow("Mode of Payment",
                        data["paymentmethod"]),
                    infoRow("Rental Fee",
                        "₱ ${data["rentalfee"] ?? 0}"),
                    infoRow("Deposit Fee",
                        "₱ ${data["deposit"] ?? 0}"),
                    infoRow("Service Fee",
                        "₱ ${data["servicefee"] ?? 0}"),
                    infoRow("Total",
                        "₱ ${data["totalprice"] ?? 0}",
                        isTotal: true),

                    const SizedBox(height: 15),

                    // ================= BUTTON =================
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.all(12),
                        ),
                        child: const Text(
                          "Close",
                          style: TextStyle(color: Colors.white),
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
                      radius: 12,
                      backgroundColor: Colors.black,
                      child: Icon(Icons.close,
                          size: 14, color: Colors.white),
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  // ================= TABLE ROW =================
  Widget tableRow(String title, dynamic value) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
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

  // ================= INFO ROW =================
  Widget infoRow(String title, dynamic value,
      {bool isTotal = false}) {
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
            ),
          ),
        ],
      ),
    );
  }
}