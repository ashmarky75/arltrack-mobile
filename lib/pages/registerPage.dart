import 'package:flutter/material.dart';
import 'termsPage.dart';
import 'otpPage.dart';
import 'loginPage.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final _formKey = GlobalKey<FormState>();

  final TextEditingController fullnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // 🔥 FOCUS NODES
  final fullNameFocus = FocusNode();
  final emailFocus = FocusNode();
  final phoneFocus = FocusNode();
  final passwordFocus = FocusNode();
  final confirmPasswordFocus = FocusNode();

  bool isChecked = false;
  bool showPassword = false;
  bool showConfirmPassword = false;

  // PASSWORD VALIDATIONS
  bool hasUppercase = false;
  bool hasLowercase = false;
  bool hasNumber = false;
  bool hasSpecial = false;
  bool hasLength = false;

  void validatePassword(String password){
    setState(() {
      hasLength = password.length >= 8;
      hasUppercase = password.contains(RegExp(r'[A-Z]'));
      hasLowercase = password.contains(RegExp(r'[a-z]'));
      hasNumber = password.contains(RegExp(r'[0-9]'));
      hasSpecial = password.contains(RegExp(r'[!@#\$&*~]'));
    });
  }

  bool isPasswordValid() {
    return hasLength && hasUppercase && hasLowercase && hasNumber && hasSpecial;
  }

  void formatPhone(String value) {
    if (value.startsWith("0")) {
      phoneController.text = value.substring(1);
      phoneController.selection = TextSelection.fromPosition(
        TextPosition(offset: phoneController.text.length),
      );
    }
  }

  Future openTerms() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TermsPage(
          fullname: fullnameController.text,
          email: emailController.text,
          phone: phoneController.text,
          password: passwordController.text,
        ),
      ),
    );

    if(result == true){
      setState(() {
        isChecked = true;
      });
    }
  }

  void register(){

    if(!_formKey.currentState!.validate()){
      return;
    }

    if(!isPasswordValid()){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password does not meet requirements")),
      );
      return;
    }

    if(!isChecked){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You must agree to Terms and Conditions")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context)=> OtpPage(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
          fullname: fullnameController.text.trim(),
          phone: "+63${phoneController.text.trim()}",
        ),
      ),
    );
  }

  InputDecoration inputStyle(String label){
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.black),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.black),
      ),
    );
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text("Register", style: TextStyle(color: Colors.black)),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // FULL NAME
              TextFormField(
                controller: fullnameController,
                focusNode: fullNameFocus,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) {
                  FocusScope.of(context).requestFocus(emailFocus);
                },
                style: const TextStyle(color: Colors.black),
                decoration: inputStyle("Full Name"),
                validator: (value){
                  if(value == null || value.isEmpty){
                    return "Please enter your full name";
                  }
                  return null;
                },
              ),

              const SizedBox(height:15),

              // EMAIL
              TextFormField(
                controller: emailController,
                focusNode: emailFocus,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) {
                  FocusScope.of(context).requestFocus(phoneFocus);
                },
                style: const TextStyle(color: Colors.black),
                decoration: inputStyle("Email"),
                validator: (value){
                  if(value == null || value.isEmpty){
                    return "Please enter your email";
                  }
                  if(!RegExp(r'\S+@\S+\.\S+').hasMatch(value)){
                    return "Enter a valid email";
                  }
                  return null;
                },
              ),

              const SizedBox(height:15),

              Row(
                children: [
                  const Text("+63 ", style: TextStyle(color: Colors.black)),
                  Expanded(
                    child: TextFormField(
                      controller: phoneController,
                      focusNode: phoneFocus,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) {
                        FocusScope.of(context).requestFocus(passwordFocus);
                      },
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(color: Colors.black),
                      decoration: inputStyle("Phone Number"),
                      onChanged: formatPhone,
                      validator: (value){
                        if(value == null || value.isEmpty){
                          return "Enter phone number";
                        }
                        if(!RegExp(r'^9\d{9}$').hasMatch(value)){
                          return "Invalid PH number";
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height:15),

              // PASSWORD
              TextFormField(
                controller: passwordController,
                focusNode: passwordFocus,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) {
                  FocusScope.of(context).requestFocus(confirmPasswordFocus);
                },
                obscureText: !showPassword,
                style: const TextStyle(color: Colors.black),
                decoration: inputStyle("Password").copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      showPassword ? Icons.visibility : Icons.visibility_off,
                      color: Colors.black,
                    ),
                    onPressed: (){
                      setState(() {
                        showPassword = !showPassword;
                      });
                    },
                  ),
                ),
                onChanged: validatePassword,
              ),

              const SizedBox(height:10),

              buildCheck("At least 8 characters", hasLength),
              buildCheck("Uppercase letter", hasUppercase),
              buildCheck("Lowercase letter", hasLowercase),
              buildCheck("Number", hasNumber),
              buildCheck("Special character", hasSpecial),

              const SizedBox(height:15),

              // CONFIRM PASSWORD
              TextFormField(
                controller: confirmPasswordController,
                focusNode: confirmPasswordFocus,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  FocusScope.of(context).unfocus();
                  register(); // 🔥 AUTO REGISTER
                },
                obscureText: !showConfirmPassword,
                style: const TextStyle(color: Colors.black),
                decoration: inputStyle("Confirm Password").copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      showConfirmPassword ? Icons.visibility : Icons.visibility_off,
                      color: Colors.black,
                    ),
                    onPressed: (){
                      setState(() {
                        showConfirmPassword = !showConfirmPassword;
                      });
                    },
                  ),
                ),
                validator: (value){
                  if(value != passwordController.text){
                    return "Passwords do not match";
                  }
                  return null;
                },
              ),

              const SizedBox(height:20),

              Row(
                children: [
                  Checkbox(
                    value: isChecked,
                    onChanged: (value){
                      if(!isChecked){
                        openTerms();
                      } else {
                        setState(() {
                          isChecked = false;
                        });
                      }
                    },
                  ),
                  const Expanded(
                    child: Text(
                      "Agree to Terms and Conditions",
                      style: TextStyle(color: Colors.black),
                    ),
                  )
                ],
              ),

              const SizedBox(height:20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: register,
                  child: const Text("Join ARL"),
                ),
              ),

              const SizedBox(height:20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Already have an account? ",
                    style: TextStyle(color: Colors.black),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginPage(),
                        ),
                      );
                    },
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCheck(String text, bool value){
    return Row(
      children: [
        Icon(value ? Icons.check : Icons.close, color: Colors.black),
        const SizedBox(width:5),
        Text(text, style: const TextStyle(color: Colors.black)),
      ],
    );
  }
}