import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/green_clip_path.dart';

/// Forgot password screen with Firebase password reset (requirement 05).
/// Demonstrates Navigator.pop to return (requirement 04).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (_emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập email')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final success =
        await authProvider.resetPassword(email: _emailController.text);

    if (!mounted) return;

    if (success) {
      setState(() => _emailSent = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(authProvider.errorMessage ?? 'Gửi email thất bại'),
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
              child: _emailSent ? _buildSuccessView() : _buildFormView(authProvider),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormView(AuthProvider authProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),
        const Center(
          child: Text("Quên mật khẩu",
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 30),
        const Text(
          "Nhập email của bạn, chúng tôi sẽ gửi hướng dẫn đặt lại mật khẩu.",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 30),
        const Text("Email",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextField(
          controller: _emailController,
          decoration: const InputDecoration(
            border: UnderlineInputBorder(),
            hintText: 'Nhập email của bạn',
            prefixIcon: Icon(Icons.email),
          ),
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 30),
        Center(
          child: authProvider.isLoading
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: _handleReset,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.green,
                  ),
                  child:
                      const Text('Gửi', style: TextStyle(color: Colors.white)),
                ),
        ),
        const SizedBox(height: 30),
        _buildBackToLogin(),
      ],
    );
  }

  Widget _buildSuccessView() {
    return Column(
      children: [
        const SizedBox(height: 30),
        const Center(
          child: Text("Vui lòng kiểm tra email",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 30),
        const Text(
          "Chúng tôi đã gửi hướng dẫn đặt lại mật khẩu đến email của bạn.",
          style: TextStyle(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        Center(
          child: Image.asset("assets/images/envelope.png",
              width: 136, height: 151.55),
        ),
        const SizedBox(height: 30),
        _buildBackToLogin(),
      ],
    );
  }

  Widget _buildBackToLogin() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Quay lại?", style: TextStyle(fontSize: 16)),
        const SizedBox(width: 10),
        TextButton(
          // Navigator.pop returns to previous screen (requirement 04)
          onPressed: () => Navigator.pop(context),
          child:
              const Text("Đăng nhập", style: TextStyle(color: Colors.blue)),
        ),
      ],
    );
  }
}
