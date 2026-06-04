import 'package:flutter/material.dart';
import 'package:flutter_application_5/services/user.dart';
import 'package:flutter_application_5/widgets/alert.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  UserService user = UserService();
  final formKey = GlobalKey<FormState>();

  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  bool isLoading = false;
  bool showPass = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFCE4EC), // Soft Pink
              Color(0xFFEDE7F6), // Soft Purple
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 30),

                /// ICON USER
                Container(
                  height: 110,
                  width: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.pink.shade300,
                        Colors.purple.shade300,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.shade100,
                        blurRadius: 15,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 60,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 30),

                /// CARD LOGIN
                Card(
                  elevation: 12,
                  shadowColor: Colors.purple.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            "Selamat Datang",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Silahkan login untuk melanjutkan",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),

                          const SizedBox(height: 25),

                          /// EMAIL
                          TextFormField(
                            controller: email,
                            style: const TextStyle(),
                            decoration: _inputDecoration(
                              label: "Email",
                              icon: Icons.email,
                            ),
                            validator: (value) =>
                                value!.isEmpty ? 'Email harus diisi' : null,
                          ),

                          const SizedBox(height: 15),

                          /// PASSWORD
                          TextFormField(
                            controller: password,
                            obscureText: showPass,
                            style: const TextStyle(),
                            decoration: _inputDecoration(
                              label: "Password",
                              icon: Icons.lock,
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() => showPass = !showPass);
                                },
                                icon: Icon(
                                  showPass
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.pink.shade300,
                                ),
                              ),
                            ),
                            validator: (value) =>
                                value!.isEmpty ? 'Password harus diisi' : null,
                          ),

                          const SizedBox(height: 30),

                          /// BUTTON LOGIN
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              backgroundColor: Colors.purple.shade400,
                              shadowColor: Colors.pink.shade200,
                              elevation: 6,
                            ),
                            onPressed: isLoading
                                ? null
                                : () async {
                                    if (formKey.currentState!.validate()) {
                                      setState(() => isLoading = true);

                                      var data = {
                                        "email": email.text,
                                        "password": password.text,
                                      };

                                      var result =
                                          await user.loginUser(data);

                                      if (mounted) {
                                        setState(() => isLoading = false);
                                      }

                                      if (result.status == true) {
                                        AlertMessage().showAlert(
                                          context,
                                          result.message,
                                          true,
                                        );

                                        Future.delayed(
                                            const Duration(seconds: 2), () {
                                          if (mounted) {
                                            Navigator.pushReplacementNamed(
                                              context,
                                              '/dashboard',
                                            );
                                          }
                                        });
                                      } else {
                                        AlertMessage().showAlert(
                                          context,
                                          result.message,
                                          false,
                                        );
                                      }
                                    }
                                  },
                            child: isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : Text(
                                    "LOGIN",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      letterSpacing: 1,
                                    ),
                                  ),
                          ),

                          const SizedBox(height: 25),

                          /// REGISTER LINK
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "Belum punya akun? ",
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(context, '/register');
                                },
                                child: Text(
                                  "Register",
                                  style: TextStyle(
                                    color: Colors.purple.shade500,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// INPUT DECORATION
  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: Colors.purple.shade400,
      ),
      prefixIcon: Icon(icon, color: Colors.pink.shade300),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white.withOpacity(0.95),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: Colors.purple.shade300,
          width: 2,
        ),
      ),
    );
  }
}
