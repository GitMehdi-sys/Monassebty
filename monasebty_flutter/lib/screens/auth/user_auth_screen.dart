import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/estimate_provider.dart';
import '../../widgets/brand_mark.dart';

class UserAuthScreen extends StatefulWidget {
  final VoidCallback onSuccess;
  final VoidCallback onOpenVendorPortal;
  final VoidCallback onOpenAdminPortal;

  const UserAuthScreen({
    super.key,
    required this.onSuccess,
    required this.onOpenVendorPortal,
    required this.onOpenAdminPortal,
  });

  @override
  State<UserAuthScreen> createState() => _UserAuthScreenState();
}

class _UserAuthScreenState extends State<UserAuthScreen> {
  bool _isSignUp = false;
  bool _awaitingOtp = false;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(text: '+923');
  final _otpCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final auth = context.read<AuthProvider>();
    final phone = _phoneCtrl.text.trim();
    final name = _nameCtrl.text.trim();

    bool ok;
    if (_isSignUp) {
      ok = await auth.sendSignUpOtp(name, phone);
    } else {
      ok = await auth.sendSignInOtp(phone);
    }
    if (!mounted) return;
    if (ok) {
      setState(() => _awaitingOtp = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTP sent! Check backend logs in development mode.')),
      );
    } else if (auth.error != null) {
      _showErr(auth.error!);
    }
  }

  Future<void> _verifyOtp() async {
    final auth = context.read<AuthProvider>();
    final estimate = context.read<EstimateProvider>();
    final phone = _phoneCtrl.text.trim();
    final otp = _otpCtrl.text.trim();

    bool ok;
    if (_isSignUp) {
      ok = await auth.verifySignUpOtp(
        fullName: _nameCtrl.text.trim(),
        phone: phone,
        otp: otp,
      );
    } else {
      ok = await auth.verifySignInOtp(phone, otp);
    }
    if (!mounted) return;
    if (ok) {
      await estimate.fetchEstimation();
      widget.onSuccess();
    } else if (auth.error != null) {
      _showErr(auth.error!);
    }
  }

  void _showErr(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: AppColors.danger, content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final auth = context.watch<AuthProvider>();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: BrandMark(markSize: 40)),
                const SizedBox(height: 18),
                Text(
                  _isSignUp ? loc.t('Create Couple Account') : loc.t('Sign In to Monasebty'),
                  textAlign: TextAlign.center,
                  style: AppTheme.displayStyle(loc.locale, fontSize: 30),
                ),
                const SizedBox(height: 6),
                Text(
                  loc.t('Access your saved budget estimations, booking requests, and verified reviews.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13.5),
                ),
                const SizedBox(height: 22),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: false, label: Text(loc.t('Sign In'))),
                    ButtonSegment(value: true, label: Text(loc.t('Sign Up'))),
                  ],
                  selected: {_isSignUp},
                  onSelectionChanged: (val) {
                    setState(() {
                      _isSignUp = val.first;
                      _awaitingOtp = false;
                      _otpCtrl.clear();
                    });
                  },
                ),
                const SizedBox(height: 18),
                if (_isSignUp) ...[
                  TextField(
                    controller: _nameCtrl,
                    enabled: !_awaitingOtp,
                    decoration: InputDecoration(
                      labelText: loc.t('Full Name'),
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _phoneCtrl,
                  enabled: !_awaitingOtp,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: loc.t('Phone Number'),
                    hintText: '+923001234567',
                    helperText: 'Backend expects format +923xxxxxxxxx',
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                ),
                if (_awaitingOtp) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _otpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: loc.t('6-Digit OTP Code'),
                      prefixIcon: const Icon(Icons.lock_clock_outlined),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (!_awaitingOtp)
                  ElevatedButton(
                    onPressed: auth.isLoading ? null : _sendOtp,
                    child: auth.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(loc.t('Send OTP')),
                  )
                else ...[
                  ElevatedButton(
                    onPressed: auth.isLoading ? null : _verifyOtp,
                    child: auth.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(loc.t('Verify & Continue')),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: auth.isLoading
                        ? null
                        : () => setState(() => _awaitingOtp = false),
                    child: Text(loc.t('Change phone number')),
                  ),
                ],
                const Divider(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: widget.onOpenVendorPortal,
                      icon: const Icon(Icons.storefront_outlined, size: 17),
                      label: const Text('Vendor Portal'),
                    ),
                    TextButton.icon(
                      onPressed: widget.onOpenAdminPortal,
                      icon: const Icon(Icons.admin_panel_settings_outlined, size: 17),
                      label: const Text('Admin Login'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
