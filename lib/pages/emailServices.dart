import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> sendOTP({
  required String name,
  required String email,
  required String otp,
}) async {
  final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

  final response = await http.post(
    url,
    headers: {
      'origin': 'http://localhost',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'service_id': 'service_qgsaen1',
      'template_id': 'template_rqb0dsd',
      'user_id': '1nSSx1EhzSCiBnRKD',
      'template_params': {
        'name': name,
        'otp_code': otp,
        'user_email': email,
        'time': DateTime.now().toString(),
      }
    }),
  );

  if (response.statusCode == 200) {
    print("✅ OTP Sent!");
  } else {
    print("❌ Failed: ${response.body}");
  }
}