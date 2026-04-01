import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'mainScreen.dart';

class PhoneOtpPage extends StatefulWidget {

  final String loginValue;
  final bool isPhone;
  final bool isRegister;
  final String? uid;

  final String? email;
  final String? password;
  final String? fullname;

  const PhoneOtpPage({
    super.key,
    required this.loginValue,
    required this.isPhone,
    required this.isRegister,
    this.uid,
    this.email,
    this.password,
    this.fullname,
  });

  @override
  State<PhoneOtpPage> createState() => _PhoneOtpPageState();
}

class _PhoneOtpPageState extends State<PhoneOtpPage> {

  List<String> otpValues = List.filled(6, "");
  List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());

  String verificationId = "";
  String phoneNumber = "";

  int secondsRemaining = 60;
  Timer? timer;
  bool canResend = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    sendOtp();
    startTimer();
  }

  // =========================
  // FORMAT PHONE
  // =========================
  String formatPhone(String phone) {
    phone = phone.trim();

    if (phone.startsWith("+63")) return phone;

    if (phone.startsWith("09")) {
      return "+63${phone.substring(1)}";
    }

    return phone;
  }

  // =========================
  // SEND OTP (FIXED)
  // =========================
  Future<void> sendOtp() async {

    setState(() => isLoading = true);

    try {

      if(widget.isPhone){
        phoneNumber = widget.loginValue;
      } else {
        String uid = widget.uid!;

        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection("user")
            .doc(uid)
            .get();

        if(!userDoc.exists){
          showMessage("Error", "User data not found");
          return;
        }

        phoneNumber = userDoc["phone"];
      }

      phoneNumber = formatPhone(phoneNumber);

      print("📲 OTP to: $phoneNumber");

      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),

        verificationCompleted: (PhoneAuthCredential credential) async {
          // OPTIONAL AUTO LOGIN (pwede mo alisin)
          print("AUTO VERIFIED");
        },

        verificationFailed: (FirebaseAuthException e) {
          setState(() => isLoading = false);
          showMessage("Error", e.message ?? "Verification failed");
        },

        codeSent: (String verId, int? resendToken) {
          setState(() {
            verificationId = verId;
            isLoading = false;
          });
        },

        codeAutoRetrievalTimeout: (String verId) {
          verificationId = verId;
        },
      );

    } catch (e) {
      setState(() => isLoading = false);
      showMessage("Error", "Failed to send OTP");
    }
  }

  // =========================
  // TIMER
  // =========================
  void startTimer(){
    timer?.cancel();

    secondsRemaining = 60;
    canResend = false;

    timer = Timer.periodic(const Duration(seconds: 1), (timer){
      if(secondsRemaining == 0){
        setState(() {
          canResend = true;
        });
        timer.cancel();
      }else{
        setState(() {
          secondsRemaining--;
        });
      }
    });
  }

  String formatTime(){
    int minutes = secondsRemaining ~/ 60;
    int seconds = secondsRemaining % 60;
    return "${minutes.toString().padLeft(2,'0')}:${seconds.toString().padLeft(2,'0')}";
  }

  // =========================
  // VERIFY OTP (FIXED)
  // =========================
  Future<void> verifyOtp() async {

    String enteredOtp = otpValues.join();

    if(enteredOtp.length < 6){
      showMessage("OTP Required", "Complete the OTP");
      return;
    }

    if(verificationId.isEmpty){
      showMessage("Error", "OTP not ready yet");
      return;
    }

    try {

      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: enteredOtp,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      String uid;

      if(widget.isRegister){

        uid = FirebaseAuth.instance.currentUser!.uid;

        await FirebaseFirestore.instance
            .collection("user")
            .doc(uid)
            .set({

          "uid": uid,
          "fullname": widget.fullname ?? "",
          "email": widget.email ?? "",
          "phone": formatPhone(phoneNumber),

          "username": "",
          "address": "",

          "profileimage": "",
          "licenseimage": "",
          "valididimage": "",

          "role": "user",
          "isverified": true,
          "createdAt": DateTime.now(),
        });

      } else {
        uid = widget.uid!;
      }

      // =========================
      // GO TO MAIN SCREEN
      // =========================
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => MainScreen(uid: uid),
        ),
        (route) => false,
      );

    } catch (e) {
      print("VERIFY ERROR: $e");
      showMessage("Error", "Invalid OTP");
    }
  }

  // =========================
  void resendOtp(){
    if(!canResend) return;
    sendOtp();
    startTimer();
  }

  void showMessage(String title, String message){
    showDialog(
      context: context,
      builder: (context)=>AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: (){
              Navigator.pop(context);
            },
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (var node in focusNodes) {
      node.dispose();
    }
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Verify Phone", style: TextStyle(color: Colors.white)),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            const SizedBox(height:40),

            isLoading
                ? const CircularProgressIndicator()
                : Text(
                    "OTP sent to $phoneNumber",
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),

            const SizedBox(height:30),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(6, (index) {
                return Container(
                  width: 45,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  child: TextField(
                    focusNode: focusNodes[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    style: const TextStyle(color: Colors.white, fontSize: 20),
                    decoration: InputDecoration(
                      counterText: "",
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.blue),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: (value) {
                      otpValues[index] = value;

                      if (value.isNotEmpty && index < 5) {
                        focusNodes[index + 1].requestFocus();
                      }

                      if (value.isEmpty && index > 0) {
                        focusNodes[index - 1].requestFocus();
                      }
                    },
                  ),
                );
              }),
            ),

            const SizedBox(height:20),

            Text(
              "Resend in ${formatTime()}",
              style: const TextStyle(color: Colors.white),
            ),

            if(canResend)
              TextButton(
                onPressed: resendOtp,
                child: const Text("Resend OTP"),
              ),

            const SizedBox(height:40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: verifyOtp,
                child: const Text("Verify"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}