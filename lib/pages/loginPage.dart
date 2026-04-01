import 'package:flutter/material.dart';
import 'registerPage.dart';
import 'mainScreen.dart';

// 🔥 FIREBASE
import 'package:firebase_auth/firebase_auth.dart';

// 🔥 LOCAL STORAGE
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();

  bool obscurePassword = true;
  bool rememberMe = false;

  @override
  void initState() {
    super.initState();
    checkAutoLogin();
    loadSavedData();
  }

  // ================= AUTO LOGIN CHECK =================
  void checkAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool("isLoggedIn") ?? false;
    String? uid = prefs.getString("uid");

    if (isLoggedIn && uid != null && uid.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainScreen(uid: uid)),
      );
    }
  }

  // ================= REMEMBER ME DATA =================
  void loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();

    String? savedEmail = prefs.getString('email');
    String? savedPassword = prefs.getString('password');

    if(savedEmail != null && savedPassword != null){
      setState(() {
        emailController.text = savedEmail;
        passwordController.text = savedPassword;
        rememberMe = true;
      });
    }
  }

  // ================= LOGIN =================
  void login() async {

    if(!_formKey.currentState!.validate()){
      return;
    }

    try {

      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      final prefs = await SharedPreferences.getInstance();

      // 🔥 REMEMBER ME
      if(rememberMe){
        await prefs.setString('email', emailController.text.trim());
        await prefs.setString('password', passwordController.text.trim());
      } else {
        await prefs.remove('email');
        await prefs.remove('password');
      }

      // 🔥 SAVE LOGIN STATE
      await prefs.setBool("isLoggedIn", true);
      await prefs.setString("uid", uid);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MainScreen(uid: uid),
        ),
      );

    } on FirebaseAuthException catch (e){

      String message = "Login Failed";

      if(e.code == "user-not-found"){
        message = "User not found";
      } else if(e.code == "wrong-password"){
        message = "Wrong password";
      }

      showDialog(
        context: context,
        builder: (context)=> AlertDialog(
          title: const Text("Error"),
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

    } catch (e){

      showDialog(
        context: context,
        builder: (context)=> const AlertDialog(
          title: Text("Error"),
          content: Text("Something went wrong"),
        ),
      );

    }
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal:30),

          child: Form(
            key: _formKey,

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                const Text(
                  "Welcome Back",
                  style: TextStyle(
                    fontSize:28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height:40),

                TextFormField(
                  controller: emailController,
                  focusNode: emailFocus,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) {
                    FocusScope.of(context).requestFocus(passwordFocus);
                  },
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: "Email Address",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value){
                    if(value == null || value.isEmpty){
                      return "This field cannot be empty";
                    }
                    if(!RegExp(r'\S+@\S+\.\S+').hasMatch(value)){
                      return "Invalid email format";
                    }
                    return null;
                  },
                ),

                const SizedBox(height:20),

                TextFormField(
                  controller: passwordController,
                  focusNode: passwordFocus,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) {
                    FocusScope.of(context).unfocus();
                    login();
                  },
                  obscureText: obscurePassword,
                  decoration: InputDecoration(
                    hintText: "Password",
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: (){
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (value){
                    if(value == null || value.isEmpty){
                      return "This field cannot be empty";
                    }
                    if(value.length < 8){
                      return "Password must be at least 8 characters";
                    }
                    return null;
                  },
                ),

                const SizedBox(height:10),

                Row(
                  children: [

                    Checkbox(
                      value: rememberMe,
                      onChanged: (value){
                        setState(() {
                          rememberMe = value!;
                        });
                      },
                    ),

                    const Text("Remember me"),

                    const Spacer(),

                    const Text(
                      "Forgot Password?",
                      style: TextStyle(
                        color: Colors.red,
                        fontSize:12,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height:20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical:16),
                    ),
                    onPressed: login,
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize:18,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height:25),

                const Text("or login with"),

                const SizedBox(height:15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    OutlinedButton.icon(
                      onPressed: (){},
                      icon: const Icon(Icons.facebook),
                      label: const Text("Facebook"),
                    ),

                    const SizedBox(width:15),

                    OutlinedButton.icon(
                      onPressed: (){},
                      icon: const Icon(Icons.g_mobiledata),
                      label: const Text("Google"),
                    ),
                  ],
                ),

                const SizedBox(height:25),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    const Text("Don't have an account? "),

                    GestureDetector(
                      onTap: (){
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegisterPage(),
                          ),
                        );
                      },
                      child: const Text(
                        "Register",
                        style: TextStyle(color: Colors.red),
                      ),
                    )

                  ],
                )

              ],
            ),
          ),
        ),
      ),
    );
  }
}