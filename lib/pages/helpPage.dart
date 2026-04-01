import 'package:flutter/material.dart';

class HelpAndSupportPage extends StatelessWidget {
  final String uid;

  const HelpAndSupportPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],

      appBar: AppBar(
        title: const Text("Help & Support"),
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
            children: [

              const Text(
                "How can we help you?",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              // 🔥 FAQ SECTION
              const Text(
                "Frequently Asked Questions",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              faqItem(
                "How do I book a car?",
                "Go to the home page, select a car, choose your date, and confirm your booking.",
              ),

              faqItem(
                "How do I cancel a booking?",
                "Go to your reservations and select the booking you want to cancel.",
              ),

              faqItem(
                "When do I pay?",
                "Payments are required before confirming your booking.",
              ),

              faqItem(
                "Can I edit my profile?",
                "Yes, go to Profile > Edit Profile to update your information.",
              ),

              const SizedBox(height: 25),

              // 🔥 CONTACT SECTION
              const Text(
                "Contact Support",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              contactBox(Icons.email, "Email", "support@yourapp.com"),
              contactBox(Icons.phone, "Phone", "+63 912 345 6789"),

              const SizedBox(height: 20),

              const Text(
                "We usually respond within 24 hours.",
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ================= FAQ WIDGET =================
  static Widget faqItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(answer),
        ],
      ),
    );
  }

  // ================= CONTACT WIDGET =================
  static Widget contactBox(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(value),
            ],
          )
        ],
      ),
    );
  }
}