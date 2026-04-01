import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';

// 🔥 IMPORT PAGES
import './pages/landingPage.dart';
import './pages/homePage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // 🔥 CHECK SAVE STATE
  Future<Map<String, dynamic>> getLoginData() async {
    final prefs = await SharedPreferences.getInstance();

    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    String? uid = prefs.getString('uid');

    return {
      "isLoggedIn": isLoggedIn,
      "uid": uid,
    };
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      home: FutureBuilder<Map<String, dynamic>>(
        future: getLoginData(),
        builder: (context, snapshot) {

          // 🔄 LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final data = snapshot.data!;
          final bool isLoggedIn = data["isLoggedIn"];
          final String? uid = data["uid"];

          // 🔥 DECISION
          Widget child;

          if (isLoggedIn && uid != null && uid.isNotEmpty) {
            child = HomePage(uid: uid); // ✅ AUTO LOGIN
          } else {
            child = const LandingPage(); // ❌ NOT LOGGED
          }

          return InternetWrapper(child: child);
        },
      ),
    );
  }
}

// ================= INTERNET WRAPPER =================
class InternetWrapper extends StatefulWidget {
  final Widget child;

  const InternetWrapper({super.key, required this.child});

  @override
  State<InternetWrapper> createState() => _InternetWrapperState();
}

class _InternetWrapperState extends State<InternetWrapper> {
  bool hasInternet = true;

  @override
  void initState() {
    super.initState();
    checkInternet();

    Connectivity().onConnectivityChanged.listen((event) {
      checkInternet();
    });
  }

  Future<void> checkInternet() async {
    var result = await Connectivity().checkConnectivity();

    setState(() {
      hasInternet = result != ConnectivityResult.none;
    });
  }

  @override
  Widget build(BuildContext context) {

    if (!hasInternet) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.wifi_off, color: Colors.white, size: 50),
              SizedBox(height: 10),
              Text(
                "No Internet Connection",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          ),
        ),
      );
    }

    return widget.child;
  }
}