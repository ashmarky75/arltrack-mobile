import 'package:flutter/material.dart';

class TandCPage extends StatelessWidget {
  final String uid;

  const TandCPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],

      appBar: AppBar(
        title: const Text("Terms and Conditions"),
        backgroundColor: const Color(0xFF1F5A6E),

        // 🔥 BACK BUTTON
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [

              Text(
                "Terms and Conditions",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 10),

              Text(
                "Welcome to our car rental application. By using this app, you agree to the following terms and conditions.",
              ),

              SizedBox(height: 15),

              Text(
                "1. User Responsibility",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "Users are responsible for providing accurate information and maintaining the confidentiality of their account.",
              ),

              SizedBox(height: 15),

              Text(
                "2. Booking Policy",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "All bookings must be made through the application. Cancellation policies may apply depending on the booking.",
              ),

              SizedBox(height: 15),

              Text(
                "3. Payment Terms",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "Payments must be completed before confirmation of booking. Refunds are subject to review.",
              ),

              SizedBox(height: 15),

              Text(
                "4. Prohibited Activities",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "Users must not misuse the platform or engage in fraudulent activities.",
              ),

              SizedBox(height: 15),

              Text(
                "5. Changes to Terms",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "We reserve the right to update these terms at any time without prior notice.",
              ),

              SizedBox(height: 30),

              Text(
                "For questions or support, please contact us through the Help and Support section.",
              ),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}