import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/brand_mark.dart';

class AdminAuthScreen extends StatefulWidget {
  final VoidCallback onSuccess;

  const AdminAuthScreen({super.key, required this.onSuccess});

  @override
  State<AdminAuthScreen> createState() => _AdminAuthScreenState();
}

class _AdminAuthScreenState extends State<AdminAuthScreen> {
  bool _isResetMode = false;
  int _resetStep = 0;

  final _idCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(text: '+923');
  final _otpCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();

  @override
  void dispose() {
    _idCtrl.dispose();
    _passCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.adminLogin(_idCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    if (ok) {
      widget.onSuccess();
    } else if (auth.error != null) {
      _snack(auth.error!, error: true);
    }
  }

  Future<void> _resetAction() async {
    final auth = context.read<AuthProvider>();
    if (_resetStep == 0) {
      final ok = await auth.requestAdminResetOtp(_phoneCtrl.text.trim());
      if (ok && mounted) {
        setState(() => _resetStep = 1);
        _snack('Admin reset OTP sent.');
      } else if (auth.error != null) {
        _snack(auth.error!, error: true);
      }
    } else if (_resetStep == 1) {
      final ok = await auth.verifyAdminResetOtp(
        _phoneCtrl.text.trim(),
        _otpCtrl.text.trim(),
      );
      if (ok && mounted) {
        setState(() => _resetStep = 2);
      } else if (auth.error != null) {
        _snack(auth.error!, error: true);
      }
    } else {
      final ok = await auth.resetAdminPassword(_newPassCtrl.text);
      if (ok && mounted) {
        _snack('Admin password reset. Please sign in.');
        setState(() {
          _isResetMode = false;
          _resetStep = 0;
        });
      } else if (auth.error != null) {
        _snack(auth.error!, error: true);
      }
    }
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: error ? AppColors.danger : AppColors.forest, content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Console')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: BrandMark(markSize: 38)),
                  const SizedBox(height: 16),
                  Text(
                    _isResetMode ? 'Reset Admin Password' : 'Administrator Login',
                    textAlign: TextAlign.center,
                    style: AppTheme.displayStyle('en', fontSize: 30),
                  ),
                  const SizedBox(height: 18),
                  if (!_isResetMode) ...[
                    TextField(
                      controller: _idCtrl,
                      decoration: const InputDecoration(labelText: 'Admin Username or Phone'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: auth.isLoading ? null : _login,
                      child: const Text('Sign In to Admin Panel'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => setState(() => _isResetMode = true),
                      child: const Text('Forgot Password?'),
                    ),
                  ] else ...[
                    if (_resetStep == 0)
                      TextField(
                        controller: _phoneCtrl,
                        decoration: const InputDecoration(labelText: 'Admin Phone'),
                      ),
                    if (_resetStep == 1)
                      TextField(
                        controller: _otpCtrl,
                        decoration: const InputDecoration(labelText: '6-digit OTP'),
                      ),
                    if (_resetStep == 2)
                      TextField(
                        controller: _newPassCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'New Password (min 8 chars)'),
                      ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: auth.isLoading ? null : _resetAction,
                      child: Text(
                        _resetStep == 0
                            ? 'Send Reset OTP'
                            : _resetStep == 1
                                ? 'Verify OTP'
                                : 'Update Password',
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _isResetMode = false;
                        _resetStep = 0;
                      }),
                      child: const Text('Back to Login'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
