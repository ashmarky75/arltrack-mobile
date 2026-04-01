import 'package:flutter/material.dart';
import 'homePage.dart';
import 'profilePage.dart';

// placeholder pages
class MapPage extends StatelessWidget {
  final String uid;
  const MapPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Center(child: Text("Map Page")),
      bottomNavigationBar: CustomBottomNav(currentIndex: 1, uid: uid),
    );
  }
}

class NotificationPage extends StatelessWidget {
  final String uid;
  const NotificationPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Center(child: Text("Notification Page")),
      bottomNavigationBar: CustomBottomNav(currentIndex: 2, uid: uid),
    );
  }
}

class CustomBottomNav extends StatelessWidget {

  final int currentIndex;
  final String uid;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.uid,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.symmetric(vertical: 8),

      decoration: BoxDecoration(
        color: const Color(0xFF1F5F73), // teal
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
          )
        ],
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [

          navItem(context, Icons.home, 0),
          navItem(context, Icons.menu_book, 1),
          navItem(context, Icons.notifications, 2),
          navItem(context, Icons.person, 3),

        ],
      ),
    );
  }

  Widget navItem(BuildContext context, IconData icon, int index){

    bool isActive = currentIndex == index;

    return GestureDetector(
      onTap: (){

        if(index == currentIndex) return;

        if(index == 0){
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => HomePage(uid: uid)),
          );
        }

        if(index == 1){
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => MapPage(uid: uid)),
          );
        }

        if(index == 2){
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => NotificationPage(uid: uid)),
          );
        }

        if(index == 3){
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => ProfilePage(uid: uid)),
          );
        }

      },

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),

        decoration: isActive
            ? const BoxDecoration(
                color: Color(0xFF5BC0EB), // light blue circle
                shape: BoxShape.circle,
              )
            : null,

        child: Icon(
          icon,
          color: isActive ? Colors.white : Colors.white70,
          size: 26,
        ),
      ),
    );
  }
}