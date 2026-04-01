import 'package:flutter/material.dart';
import 'homePage.dart';
import 'profilePage.dart';
import 'viewReservationPage.dart';
import 'alertsPage.dart';

class MainScreen extends StatefulWidget {
  final String uid;

  // 🔥 ADD THIS
  final int initialIndex;

  const MainScreen({
    super.key,
    required this.uid,
    this.initialIndex = 0, // default = Home
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {

  late int selectedIndex;

  @override
  void initState() {
    super.initState();

    // 🔥 IMPORTANT: use initialIndex
    selectedIndex = widget.initialIndex;
  }

  // 🔥 ALWAYS USE SAME UID
  List<Widget> get pages => [
    HomePage(uid: widget.uid),
    ViewReservationPage(uid: widget.uid), // 👉 index 1
    AlertsPage(uid: widget.uid),
    ProfilePage(uid: widget.uid),
  ];

  @override
  Widget build(BuildContext context){

    return Scaffold(

      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,

        onTap: (index){
          setState(() {
            selectedIndex = index;
          });
        },

        items: const [

          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book),
            label: "Bookings",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: "Alerts",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}