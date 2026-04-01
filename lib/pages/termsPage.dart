import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {

  final String fullname;
  final String email;
  final String phone;
  final String password;

  const TermsPage({
    super.key,
    required this.fullname,
    required this.email,
    required this.phone,
    required this.password,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Terms & Conditions",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: Column(
        children: [

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: const Text(
                """
ARL Terms and Conditions

1. Acceptance of Terms
By creating an account and using the ARL platform, you agree to comply with these Terms and Conditions.

2. User Information
You agree to provide accurate and complete information during registration including your name, email address, and phone number.

3. Account Security
You are responsible for maintaining the confidentiality of your account credentials and password.

4. Privacy Policy
Your personal information will be processed in accordance with our Privacy Policy.

5. Acceptable Use
You agree not to misuse the platform.

6. Service Availability
ARL may update services anytime.

7. Limitation of Liability
ARL is not liable for damages.

8. Updates to Terms
Terms may change anytime.

By pressing "Accept", you agree.
""",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [

                Expanded(
                  child: OutlinedButton(
                    onPressed: (){
                      Navigator.pop(context, false); // ❌ decline
                    },
                    child: const Text("Decline"),
                  ),
                ),

                const SizedBox(width:15),

                Expanded(
                  child: ElevatedButton(
                    onPressed: (){
                      // ✅ BALIK LANG SA REGISTER (IMPORTANT)
                      Navigator.pop(context, true);
                    },
                    child: const Text("Accept"),
                  ),
                ),

              ],
            ),
          )

        ],
      ),
    );
  }
}