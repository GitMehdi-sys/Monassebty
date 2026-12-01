import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/brand_mark.dart';

enum _VendorAuthMode { login, register, forgotPassword, underReview }

class VendorAuthScreen extends StatefulWidget {
  final VoidCallback onSuccess;

  const VendorAuthScreen({super.key, required this.onSuccess});

  @override
  State<VendorAuthScreen> createState() => _VendorAuthScreenState();
}

class _VendorAuthScreenState extends State<VendorAuthScreen> {
  _VendorAuthMode _mode = _VendorAuthMode.login;

  // Login controllers
  final _loginIdCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();

  // Registration controllers
  String _selectedCategory = 'Wedding Venues';
  final _regPhoneCtrl = TextEditingController(text: '+923');
  final _regPassCtrl = TextEditingController();
  final _regConfirmPassCtrl = TextEditingController();
  final _regFullNameCtrl = TextEditingController();
  final _regBrandNameCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regWhatsappCtrl = TextEditingController(text: '+923');
  final _regAddressCtrl = TextEditingController();
  final _regWebsiteCtrl = TextEditingController();
  final _regInstagramCtrl = TextEditingController();
  final _regOtpCtrl = TextEditingController();
  bool _termsAccepted = false;
  bool _regAwaitingOtp = false;
  Uint8List? _brandIconBytes;
  String? _brandIconName;
  String _brandIconMime = 'image/png';

  // Reset password controllers
  final _resetPhoneCtrl = TextEditingController(text: '+923');
  final _resetOtpCtrl = TextEditingController();
  final _resetNewPassCtrl = TextEditingController();
  int _resetStep = 0;

  static const _vendorCategories = [
    'Wedding Venues',
    'Photographers',
    'Bridal Makeup',
    'Henna Artists',
    'Bridal Wear',
    'Car Rental',
    'Wedding Cards',
  ];

  @override
  void dispose() {
    _loginIdCtrl.dispose();
    _loginPassCtrl.dispose();
    _regPhoneCtrl.dispose();
    _regPassCtrl.dispose();
    _regConfirmPassCtrl.dispose();
    _regFullNameCtrl.dispose();
    _regBrandNameCtrl.dispose();
    _regEmailCtrl.dispose();
    _regWhatsappCtrl.dispose();
    _regAddressCtrl.dispose();
    _regWebsiteCtrl.dispose();
    _regInstagramCtrl.dispose();
    _regOtpCtrl.dispose();
    _resetPhoneCtrl.dispose();
    _resetOtpCtrl.dispose();
    _resetNewPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBrandIcon() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 600);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (bytes.length > 250 * 1024) {
      _snack('Brand icon must be less than 250KB.', error: true);
      return;
    }
    final lower = picked.name.toLowerCase();
    setState(() {
      _brandIconBytes = bytes;
      _brandIconName = picked.name;
      _brandIconMime = lower.endsWith('.png') ? 'image/png' : 'image/jpeg';
    });
  }

  Future<void> _handleLogin() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.vendorLogin(
      _loginIdCtrl.text.trim(),
      _loginPassCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      widget.onSuccess();
    } else if (auth.error != null) {
      _snack(auth.error!, error: true);
    }
  }

  Future<void> _handleRegisterSendOtp() async {
    if (_regPassCtrl.text != _regConfirmPassCtrl.text) {
      _snack('Passwords do not match.', error: true);
      return;
    }
    if (_regPassCtrl.text.length < 8) {
      _snack('Password must be at least 8 characters.', error: true);
      return;
    }
    if (!_termsAccepted) {
      _snack('You must accept the vendor terms.', error: true);
      return;
    }
    if (_brandIconBytes == null || _brandIconName == null) {
      _snack('Please upload a brand icon (PNG/JPG under 250KB).', error: true);
      return;
    }

    final auth = context.read<AuthProvider>();
    final reqPayload = _buildVendorRequestMap();
    final ok = await auth.registerVendorSendOtp(
      phone: _regPhoneCtrl.text.trim(),
      password: _regPassCtrl.text,
      vendorRequest: reqPayload,
      brandIconBytes: _brandIconBytes!,
      brandIconName: _brandIconName!,
      brandIconMimeType: _brandIconMime,
    );
    if (!mounted) return;
    if (ok) {
      setState(() => _regAwaitingOtp = true);
      _snack('OTP sent! Enter the 6-digit code to submit your application.');
    } else if (auth.error != null) {
      _snack(auth.error!, error: true);
    }
  }

  Future<void> _handleRegisterVerifyOtp() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyVendorOtp(
      phone: _regPhoneCtrl.text.trim(),
      otp: _regOtpCtrl.text.trim(),
      password: _regPassCtrl.text,
      vendorRequest: _buildVendorRequestMap(),
    );
    if (!mounted) return;
    if (ok) {
      setState(() {
        _regAwaitingOtp = false;
        _mode = _VendorAuthMode.underReview;
      });
    } else if (auth.error != null) {
      _snack(auth.error!, error: true);
    }
  }

  Map<String, dynamic> _buildVendorRequestMap() {
    return {
      'category': _selectedCategory,
      'full_name': _regFullNameCtrl.text.trim(),
      'brand_name': _regBrandNameCtrl.text.trim(),
      'email': _regEmailCtrl.text.trim(),
      'whatsapp_number': _regWhatsappCtrl.text.trim(),
      'office_address': _regAddressCtrl.text.trim(),
      'website_link': _regWebsiteCtrl.text.trim(),
      'instagram_link': _regInstagramCtrl.text.trim(),
      'terms_accepted': _termsAccepted,
    };
  }

  Future<void> _handleResetStep() async {
    final auth = context.read<AuthProvider>();
    if (_resetStep == 0) {
      final ok = await auth.requestVendorResetOtp(_resetPhoneCtrl.text.trim());
      if (ok && mounted) {
        setState(() => _resetStep = 1);
        _snack('Reset OTP sent.');
      } else if (auth.error != null) {
        _snack(auth.error!, error: true);
      }
    } else if (_resetStep == 1) {
      final ok = await auth.verifyVendorResetOtp(
        _resetPhoneCtrl.text.trim(),
        _resetOtpCtrl.text.trim(),
      );
      if (ok && mounted) {
        setState(() => _resetStep = 2);
      } else if (auth.error != null) {
        _snack(auth.error!, error: true);
      }
    } else {
      final ok = await auth.resetVendorPassword(_resetNewPassCtrl.text);
      if (ok && mounted) {
        _snack('Password updated! You can now log in.');
        setState(() {
          _mode = _VendorAuthMode.login;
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
      appBar: AppBar(title: const Text('Vendor Portal')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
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
                  if (_mode == _VendorAuthMode.underReview) ...[
                    const Icon(Icons.hourglass_top, size: 52, color: AppColors.goldDark),
                    const SizedBox(height: 12),
                    Text(
                      'Application Under Review',
                      textAlign: TextAlign.center,
                      style: AppTheme.displayStyle('en', fontSize: 30),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your vendor onboarding request has been submitted to the Monasebty admin team. Once approved, sign in with your phone/username and password.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => setState(() => _mode = _VendorAuthMode.login),
                      child: const Text('Back to Vendor Login'),
                    ),
                  ] else ...[
                    SegmentedButton<_VendorAuthMode>(
                      segments: const [
                        ButtonSegment(value: _VendorAuthMode.login, label: Text('Login')),
                        ButtonSegment(value: _VendorAuthMode.register, label: Text('Register')),
                        ButtonSegment(value: _VendorAuthMode.forgotPassword, label: Text('Reset')),
                      ],
                      selected: {_mode},
                      onSelectionChanged: (v) => setState(() => _mode = v.first),
                    ),
                    const SizedBox(height: 20),
                    if (_mode == _VendorAuthMode.login) ...[
                      TextField(
                        controller: _loginIdCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Username or Phone',
                          hintText: '+923001234567 or user923...',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _loginPassCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Password'),
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: auth.isLoading ? null : _handleLogin,
                        child: const Text('Sign In as Vendor'),
                      ),
                    ] else if (_mode == _VendorAuthMode.register) ...[
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(labelText: 'Vendor Category *'),
                        items: _vendorCategories
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedCategory = v ?? _selectedCategory),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _regFullNameCtrl,
                        decoration: const InputDecoration(labelText: 'Full Name *'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _regBrandNameCtrl,
                        decoration: const InputDecoration(labelText: 'Brand / Studio Name'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _regPhoneCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Phone * (+923xxxxxxxxx)',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _regWhatsappCtrl,
                        decoration: const InputDecoration(labelText: 'WhatsApp Number'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _regEmailCtrl,
                        decoration: const InputDecoration(labelText: 'Business Email'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _regAddressCtrl,
                        decoration: const InputDecoration(labelText: 'Office Address'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _regPassCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Password (min 8 chars) *'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _regConfirmPassCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Confirm Password *'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _pickBrandIcon,
                        icon: const Icon(Icons.image_outlined, size: 18),
                        label: Text(_brandIconName ?? 'Upload Brand Icon (PNG/JPG < 250KB) *'),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _termsAccepted,
                        onChanged: (v) => setState(() => _termsAccepted = v ?? false),
                        title: const Text('I accept Monasebty Vendor Terms & Guidelines'),
                      ),
                      if (_regAwaitingOtp) ...[
                        const SizedBox(height: 8),
                        TextField(
                          controller: _regOtpCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Enter 6-digit OTP *'),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: auth.isLoading ? null : _handleRegisterVerifyOtp,
                          child: const Text('Verify OTP & Submit Application'),
                        ),
                      ] else
                        ElevatedButton(
                          onPressed: auth.isLoading ? null : _handleRegisterSendOtp,
                          child: const Text('Send Verification OTP'),
                        ),
                    ] else ...[
                      if (_resetStep == 0)
                        TextField(
                          controller: _resetPhoneCtrl,
                          decoration: const InputDecoration(labelText: 'Registered Vendor Phone'),
                        ),
                      if (_resetStep == 1)
                        TextField(
                          controller: _resetOtpCtrl,
                          decoration: const InputDecoration(labelText: '6-digit OTP'),
                        ),
                      if (_resetStep == 2)
                        TextField(
                          controller: _resetNewPassCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(labelText: 'New Password (min 8 chars)'),
                        ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: auth.isLoading ? null : _handleResetStep,
                        child: Text(
                          _resetStep == 0
                              ? 'Request Reset OTP'
                              : _resetStep == 1
                                  ? 'Verify OTP'
                                  : 'Set New Password',
                        ),
                      ),
                    ],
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
