import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/green_clip_path.dart';
import '../../config/routes.dart';

/// Signup screen with Firebase Auth + Firestore user profile (requirement 05).
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  String _selectedRole = 'Traveler';

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _countryCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.signUp(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      firstName: _firstNameCtrl.text,
      lastName: _lastNameCtrl.text,
      role: _selectedRole,
      country: _countryCtrl.text,
    );

    if (!mounted) return;

    if (success) {
      // Navigate to home and clear auth stack (requirement 04 - popUntil)
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Đăng ký thất bại'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const AuthHeader(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),
                    const Text("Sign Up",
                        style: TextStyle(
                            fontSize: 40, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 30),

                    // Role selection
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RadioListTile<String>(
                          title: const Text('Traveler'),
                          value: 'Traveler',
                          groupValue: _selectedRole,
                          onChanged: (v) => setState(() => _selectedRole = v!),
                        ),
                        RadioListTile<String>(
                          title: const Text('Guide'),
                          value: 'Guide',
                          groupValue: _selectedRole,
                          onChanged: (v) => setState(() => _selectedRole = v!),
                        ),
                        RadioListTile<String>(
                          title: const Text('Admin'),
                          value: 'Admin',
                          groupValue: _selectedRole,
                          onChanged: (v) => setState(() => _selectedRole = v!),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Name fields
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _firstNameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Họ',
                              border: UnderlineInputBorder(),
                              prefixIcon: Icon(Icons.person),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _lastNameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Tên',
                              border: UnderlineInputBorder(),
                              prefixIcon: Icon(Icons.person),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Email
                    TextFormField(
                      controller: _emailCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: UnderlineInputBorder(),
                        prefixIcon: Icon(Icons.email),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Bắt buộc';
                        if (!v.contains('@')) return 'Email không hợp lệ';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Password
                    TextFormField(
                      controller: _passwordCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Mật khẩu',
                        border: UnderlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                      ),
                      obscureText: true,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Bắt buộc';
                        if (v.length < 8) return 'Mật khẩu tối thiểu 8 ký tự';
                        return null;
                      },
                    ),
                    const SizedBox(height: 5),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Text('Mật khẩu tối thiểu 8 ký tự',
                          style: TextStyle(
                              fontSize: 14, color: Colors.grey[600])),
                    ),
                    const SizedBox(height: 20),

                    // Country
                    TextFormField(
                      controller: _countryCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Quốc gia',
                        border: UnderlineInputBorder(),
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
                    ),
                    const SizedBox(height: 20),

                    // Confirm password
                    TextFormField(
                      controller: _confirmPasswordCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Xác nhận mật khẩu',
                        border: UnderlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                      ),
                      obscureText: true,
                      validator: (v) {
                        if (v != _passwordCtrl.text) {
                          return 'Mật khẩu không khớp';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Signup button
                    Center(
                      child: authProvider.isLoading
                          ? const CircularProgressIndicator()
                          : ElevatedButton(
                              onPressed: _handleSignup,
                              style: ElevatedButton.styleFrom(
                                minimumSize:
                                    const Size(double.infinity, 50),
                                backgroundColor: Colors.green,
                              ),
                              child: const Text('Đăng ký',
                                  style: TextStyle(color: Colors.white)),
                            ),
                    ),
                    const SizedBox(height: 20),
                    const Center(
                      child: Text(
                          "Bằng việc đăng ký, bạn đồng ý với Điều khoản & Điều kiện"),
                    ),
                    const SizedBox(height: 20),

                    // Navigate back to login - Navigator.pop (requirement 04)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Đã có tài khoản?",
                            style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 5),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Đăng nhập",
                              style: TextStyle(color: Colors.blue)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
