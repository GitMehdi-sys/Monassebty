import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_config_provider.dart';
import '../providers/auth_provider.dart';

class ServerSettingsDialog extends StatefulWidget {
  const ServerSettingsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const ServerSettingsDialog(),
    );
  }

  @override
  State<ServerSettingsDialog> createState() => _ServerSettingsDialogState();
}

class _ServerSettingsDialogState extends State<ServerSettingsDialog> {
  late TextEditingController _urlController;
  late TextEditingController _originController;
  late bool _allowFallback;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final config = context.read<AppConfigProvider>();
    _urlController = TextEditingController(text: config.baseUrl);
    _originController = TextEditingController(text: config.trustedOrigin);
    _allowFallback = config.allowBetaFallback;
  }

  @override
  void dispose() {
    _urlController.dispose();
    _originController.dispose();
    super.dispose();
  }

  Future<void> _saveAndTest() async {
    setState(() => _saving = true);
    final config = context.read<AppConfigProvider>();
    final auth = context.read<AuthProvider>();
    final ok = await config.updateServerSettings(
      baseUrl: _urlController.text,
      trustedOrigin: _originController.text,
      allowBetaFallback: _allowFallback,
    );
    if (ok) {
      await auth.refreshSession();
    }
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: ok ? AppColors.success : AppColors.warning,
          content: Text(
            ok
                ? 'Connected to Monasebty backend at ${config.baseUrl}'
                : 'Backend unreachable. ${config.allowBetaFallback ? "Using local Laayoune beta fallback." : "Check server URL."}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<AppConfigProvider>();

    return AlertDialog(
      title: const Text('Backend Connection'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: config.isConnected
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      config.isConnected ? Icons.cloud_done : Icons.cloud_off,
                      color: config.isConnected ? AppColors.success : AppColors.goldDark,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        config.isConnected
                            ? 'Live Backend Connected'
                            : 'Backend Offline (${config.lastConnectionError ?? "Not reachable"})',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _urlController,
                decoration: const InputDecoration(
                  labelText: 'Backend Base URL',
                  hintText: 'http://localhost:5000',
                  helperText: 'Use http://10.0.2.2:5000 on Android Emulator',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _originController,
                decoration: const InputDecoration(
                  labelText: 'Trusted Origin Header (FRONTEND_URL)',
                  hintText: 'http://localhost:5173',
                  helperText: 'Matches backend/.env FRONTEND_URL for CSRF checks',
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Use Laayoune beta fallback when offline'),
                subtitle: const Text('Allows browsing local directory if backend is stopped'),
                value: _allowFallback,
                onChanged: (val) => setState(() => _allowFallback = val),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        ElevatedButton.icon(
          onPressed: _saving ? null : _saveAndTest,
          icon: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.sync, size: 18),
          label: const Text('Save & Test'),
        ),
      ],
    );
  }
}
