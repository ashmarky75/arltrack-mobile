import 'package:flutter/material.dart';
import 'registerPage.dart'; // IMPORT REGISTER PAGE HERE

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          

          // =====================================================
          // BACKGROUND IMAGE
          // CHANGE IMAGE HERE
          // =====================================================

          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/logo.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),



          // OPTIONAL DARK OVERLAY
          Container(
            color: Colors.black.withOpacity(0.3),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // =====================================================
                // MAIN TEXT
                // =====================================================

                const Text(
                  "TEXT HERE\nTEXT HERE\nTEXT HERE\nTEXT HERE",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 20),

                // =====================================================
                // SUB TEXT
                // =====================================================

                const Text(
                  "TEXT HERE",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 40),

                // =====================================================
                // GET STARTED BUTTON
                // =====================================================

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),

                    onPressed: () {

                      // =====================================================
                      // NAVIGATE TO REGISTER PAGE
                      // =====================================================

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterPage(),
                        ),
                      );

                    },

                    child: const Text(
                      "Get Started",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),

              ],
            ),
          ),
        ],
      ),
    );
  }
}