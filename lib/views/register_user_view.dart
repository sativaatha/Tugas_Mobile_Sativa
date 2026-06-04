import 'package:flutter/material.dart';
import 'package:flutter_application_5/services/user.dart';
import 'package:flutter_application_5/widgets/alert.dart';

class RegisterUserView extends StatefulWidget {
  const RegisterUserView({super.key});

  @override
  State<RegisterUserView> createState() => _RegisterUserViewState();
}

class _RegisterUserViewState extends State<RegisterUserView> {
  final UserService user = UserService();
  final formKey = GlobalKey<FormState>();

  final TextEditingController name = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();

  final List<String> roleChoice = ["admin", "kasir"];
  String? role;

  bool isLoading = false;
  bool obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFCE4EC),
              Color(0xFFEDE7F6),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 40),

                /// ICON ATAS (SAMA LOGIN)
                Container(
                  width: 110,
                  height: 110,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFF06292),
                        Color(0xFFBA68C8),
                      ],
                    ),
                  ),
                  child: const Icon(
                    Icons.person_add_rounded,
                    size: 55,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 30),

                /// CARD FORM
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.97),
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.18),
                        blurRadius: 25,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: [
                        Text(
                          "Buat Akun",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Silakan daftar untuk melanjutkan",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),

                        const SizedBox(height: 26),

                        _inputField(
                          controller: name,
                          hint: "Nama",
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 16),

                        _inputField(
                          controller: email,
                          hint: "Email",
                          icon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 16),

                        /// ROLE (SAMAIN LOGIN)
                        SizedBox(
                          height: 56,
                          child: DropdownButtonFormField(
                            value: role,
                            decoration: _decoration(
                              hint: "Role",
                              icon: Icons.work_outline,
                            ),
                            items: roleChoice
                                .map(
                                  (r) => DropdownMenuItem(
                                    value: r,
                                    child: Text(r),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => role = v.toString()),
                            validator: (v) =>
                                v == null ? "Role wajib dipilih" : null,
                          ),
                        ),

                        const SizedBox(height: 16),

                        _inputField(
                          controller: password,
                          hint: "Password",
                          icon: Icons.lock_outline,
                          obscure: obscurePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.pink.shade300,
                            ),
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                          ),
                        ),

                        const SizedBox(height: 28),

                        /// BUTTON DAFTAR (SAMA LOGIN)
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              elevation: 6,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              backgroundColor:
                                  const Color(0xFFAB47BC),
                            ),
                            onPressed: isLoading
                                ? null
                                : () async {
                                    if (!formKey.currentState!.validate())
                                      return;

                                    setState(() => isLoading = true);

                                    var result =
                                        await user.registerUser({
                                      "name": name.text,
                                      "email": email.text,
                                      "role": role,
                                      "password": password.text,
                                    });

                                    if (mounted) {
                                      setState(() => isLoading = false);
                                    }

                                    if (result.status == true) {
                                      AlertMessage().showAlert(
                                        context,
                                        "Register berhasil",
                                        true,
                                      );
                                      Navigator.pushNamedAndRemoveUntil(
                                        context,
                                        '/login',
                                        (_) => false,
                                      );
                                    } else {
                                      AlertMessage().showAlert(
                                        context,
                                        result.message,
                                        false,
                                      );
                                    }
                                  },
                            child: isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    "DAFTAR",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            "Sudah punya akun? Login",
                            style: TextStyle(
                              color: Colors.purple.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// INPUT FIELD (PILL – SAMA LOGIN)
  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffixIcon,
  }) {
    return SizedBox(
      height: 56,
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(fontSize: 14),
        decoration: _decoration(
          hint: hint,
          icon: icon,
          suffixIcon: suffixIcon,
        ),
        validator: (v) => v!.isEmpty ? "$hint wajib diisi" : null,
      ),
    );
  }

  /// DECORATION (IDENTIK LOGIN)
  InputDecoration _decoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 14,
        color: Colors.grey.shade500,
      ),
      prefixIcon: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Icon(
          icon,
          color: Colors.pink.shade300,
        ),
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
    );
  }
}
