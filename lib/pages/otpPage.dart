import 'dart:async';
import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class OtpPage extends StatefulWidget {

  final String email;
  final String password;
  final String fullname;
  final String phone;

  const OtpPage({
    super.key,
    required this.email,
    required this.password,
    required this.fullname,
    required this.phone,
  });

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {

  List<String> otpValues = List.filled(6, "");
  List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());

  String generatedOtp = "";
  DateTime otpCreatedTime = DateTime.now();

  int secondsRemaining = 300;
  Timer? timer;

  bool canResend = false;

  String? verificationId; // 🔥 for phone auth

  @override
  void initState() {
    super.initState();
    generateAndSendOtp();
    startTimer();
  }

  // =========================
  // GENERATE EMAIL OTP
  // =========================
  void generateAndSendOtp(){
    final random = Random();

    generatedOtp = (100000 + random.nextInt(900000)).toString();
    otpCreatedTime = DateTime.now();

    otpValues = List.filled(6, "");

    sendOtpEmail(widget.email, generatedOtp);
  }

  // =========================
  // TIMER
  // =========================
  void startTimer(){
    timer?.cancel();

    secondsRemaining = 300;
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
  // 🔥 VERIFY OTP + REGISTER + PHONE AUTH
  // =========================
  void verifyOtp() async {

    String enteredOtp = otpValues.join();

    if(enteredOtp.length < 6){
      showMessage("OTP Required", "Please complete the OTP.");
      return;
    }

    if(DateTime.now().difference(otpCreatedTime).inMinutes >= 5){
      otpValues = List.filled(6, "");
      setState(() {});
      showMessage("Expired", "OTP expired. Please resend.");
      return;
    }

    if(enteredOtp != generatedOtp){
      showMessage("Invalid OTP", "Incorrect OTP.");
      return;
    }

    try {

      // =========================
      // 🔐 CREATE EMAIL ACCOUNT
      // =========================
      UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: widget.email,
        password: widget.password,
      );

      User user = userCredential.user!;

      // =========================
      // 📱 SEND PHONE OTP (Firebase)
      // =========================
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: widget.phone,

        verificationCompleted: (PhoneAuthCredential credential) async {
          await user.linkWithCredential(credential);
        },

        verificationFailed: (FirebaseAuthException e) {
          showMessage("Phone Error", e.message ?? "Phone verification failed");
        },

        codeSent: (String verId, int? resendToken) async {

          verificationId = verId;

          // 👉 Show dialog to input SMS OTP
          String smsCode = await showSmsDialog();

          PhoneAuthCredential credential = PhoneAuthProvider.credential(
            verificationId: verificationId!,
            smsCode: smsCode,
          );

          await user.linkWithCredential(credential);
        },

        codeAutoRetrievalTimeout: (String verId) {
          verificationId = verId;
        },
      );

      // =========================
      // 🔥 SAVE TO FIRESTORE
      // =========================
      await FirebaseFirestore.instance.collection("user").doc(user.uid).set({
        "uid": user.uid,
        "fullname": widget.fullname,
        "email": widget.email,
        "phone": widget.phone,

        "username": "",
        "address": "",

        "profileimage": "",
        "licenseimage": "",
        "valididimage": "",

        "role": "user",
        "isverified": true,

        "createdAt": DateTime.now(),
      });

      showMessage("Success", "Account + Phone linked!", isSuccess: true);

    } catch (e) {
      showMessage("Error", e.toString());
    }
  }

  // =========================
  // SMS OTP INPUT DIALOG
  // =========================
  Future<String> showSmsDialog() async {

    String smsCode = "";

    await showDialog(
      context: context,
      builder: (context){
        return AlertDialog(
          title: const Text("Enter SMS Code"),
          content: TextField(
            keyboardType: TextInputType.number,
            onChanged: (value){
              smsCode = value;
            },
          ),
          actions: [
            TextButton(
              onPressed: (){
                Navigator.pop(context);
              },
              child: const Text("OK"),
            )
          ],
        );
      }
    );

    return smsCode;
  }

  // =========================
  // RESEND OTP
  // =========================
  void resendOtp(){
    if(!canResend) return;

    generateAndSendOtp();
    startTimer();
    setState(() {});
  }

  // =========================
  // EMAILJS
  // =========================
  Future<void> sendOtpEmail(String email,String otp) async {

    const serviceId = "service_qgsaen1";
    const templateId = "template_rqb0dsd";
    const publicKey = "1nSSx1EhzSCiBnRKD";

    final url = Uri.parse("https://api.emailjs.com/api/v1.0/email/send");

    await http.post(
      url,
      headers: {
        "origin": "http://localhost",
        "Content-Type": "application/json"
      },
      body: jsonEncode({
        "service_id": serviceId,
        "template_id": templateId,
        "user_id": publicKey,
        "template_params": {
          "name": widget.fullname,
          "otp_code": otp,
          "user_email": email,
          "time": DateTime.now().toString(),
        }
      }),
    );
  }

  void showMessage(String title, String message, {bool isSuccess = false}){
    showDialog(
      context: context,
      builder: (context)=>AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: (){
              Navigator.pop(context);

              if(isSuccess){
                Navigator.pop(context);
                Navigator.pop(context);
              }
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
        title: const Text("Verify Email", style: TextStyle(color: Colors.white)),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            const SizedBox(height:40),

            Text(
              "OTP sent to ${widget.email}",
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