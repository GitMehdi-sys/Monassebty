import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_config_provider.dart';

class CardEditorScreen extends StatefulWidget {
  final String cardId;
  final String fallbackTitle;
  final String fallbackImageUrl;

  const CardEditorScreen({
    super.key,
    required this.cardId,
    required this.fallbackTitle,
    required this.fallbackImageUrl,
  });

  @override
  State<CardEditorScreen> createState() => _CardEditorScreenState();
}

class _CardEditorScreenState extends State<CardEditorScreen> {
  bool _loading = true;
  String? _error;
  String? _frontImage;

  final _headlineCtrl = TextEditingController(text: 'Bismillahir Rahmanir Rahim');
  final _coupleCtrl = TextEditingController(text: 'Salma & Youssef');
  final _dateCtrl = TextEditingController(text: 'Saturday, August 15, 2026 · 7:00 PM');
  final _venueCtrl = TextEditingController(text: 'Palais des Roses · Laayoune');
  final _messageCtrl = TextEditingController(
    text: 'Together with our families, we joyfully invite you to celebrate our wedding.',
  );

  Color _textColor = AppColors.forest;
  Color _cardBgColor = const Color(0xFFFAF7F0);
  double _fontSize = 28;
  bool _showOrnamentBorder = true;

  @override
  void initState() {
    super.initState();
    _loadEditableCard();
  }

  @override
  void dispose() {
    _headlineCtrl.dispose();
    _coupleCtrl.dispose();
    _dateCtrl.dispose();
    _venueCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadEditableCard() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final config = context.read<AppConfigProvider>();
    try {
      final data = await config.publicService.getEditableCardData(widget.cardId);
      if (!mounted) return;
      final img = (data['frontImage'] ?? '').toString();
      setState(() {
        _frontImage = img.isNotEmpty
            ? config.apiClient.resolveMediaUrl(img)
            : widget.fallbackImageUrl;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _frontImage = widget.fallbackImageUrl;
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _copyCardTextSummary() {
    final text = '''
${_headlineCtrl.text}
${_coupleCtrl.text}
${_messageCtrl.text}
${_dateCtrl.text}
${_venueCtrl.text}
'''.trim();
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Customized invitation text copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 920;

    final canvasPreview = Container(
      constraints: const BoxConstraints(minHeight: 420),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardBgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _showOrnamentBorder ? AppColors.gold : AppColors.border,
          width: _showOrnamentBorder ? 3 : 1,
        ),
        image: _frontImage != null && _frontImage!.isNotEmpty
            ? DecorationImage(
                image: NetworkImage(_frontImage!),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  _cardBgColor.withValues(alpha: 0.78),
                  BlendMode.lighten,
                ),
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.forest.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          border: _showOrnamentBorder
              ? Border.all(color: AppColors.gold.withValues(alpha: 0.65), width: 1.5)
              : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _headlineCtrl.text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
                color: _textColor.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              _coupleCtrl.text,
              textAlign: TextAlign.center,
              style: AppTheme.displayStyle(
                loc.locale,
                fontSize: _fontSize,
                fontWeight: FontWeight.w700,
                color: _textColor,
              ),
            ),
            const SizedBox(height: 14),
            Container(width: 64, height: 1.5, color: AppColors.gold),
            const SizedBox(height: 14),
            Text(
              _messageCtrl.text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.5,
                color: _textColor,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              _dateCtrl.text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _venueCtrl.text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textColor.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );

    final controls = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Customize Invitation', style: AppTheme.displayStyle(loc.locale, fontSize: 26)),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(
              'Loaded local studio defaults (backend: $_error)',
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _headlineCtrl,
            decoration: const InputDecoration(labelText: 'Opening Line'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _coupleCtrl,
            decoration: const InputDecoration(labelText: 'Couple Names'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _messageCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Invitation Message'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _dateCtrl,
            decoration: const InputDecoration(labelText: 'Date & Time'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _venueCtrl,
            decoration: const InputDecoration(labelText: 'Venue'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Text('Name Size:', style: TextStyle(fontWeight: FontWeight.w700)),
              Expanded(
                child: Slider(
                  min: 22,
                  max: 48,
                  value: _fontSize,
                  onChanged: (v) => setState(() => _fontSize = v),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Ink:', style: TextStyle(fontWeight: FontWeight.w700)),
              ...[
                AppColors.forest,
                const Color(0xFF4A2C2A),
                AppColors.goldDark,
                Colors.black87,
              ].map((c) => GestureDetector(
                    onTap: () => setState(() => _textColor = c),
                    child: CircleAvatar(
                      radius: 13,
                      backgroundColor: c,
                      child: _textColor == c
                          ? const Icon(Icons.check, size: 15, color: Colors.white)
                          : null,
                    ),
                  )),
              const SizedBox(width: 8),
              const Text('Paper:', style: TextStyle(fontWeight: FontWeight.w700)),
              ...[
                const Color(0xFFFAF7F0),
                Colors.white,
                AppColors.surface,
                const Color(0xFFFDF2EB),
              ].map((c) => GestureDetector(
                    onTap: () => setState(() => _cardBgColor = c),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _cardBgColor == c ? AppColors.forest : AppColors.border,
                          width: _cardBgColor == c ? 2 : 1,
                        ),
                      ),
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Gold Arch Frame'),
            value: _showOrnamentBorder,
            onChanged: (v) => setState(() => _showOrnamentBorder = v),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _copyCardTextSummary,
            icon: const Icon(Icons.copy_all, size: 18),
            label: const Text('Copy Invitation Wording'),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text('${widget.fallbackTitle} · Studio')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(isWide ? 28 : 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: canvasPreview),
                            const SizedBox(width: 24),
                            Expanded(flex: 5, child: controls),
                          ],
                        )
                      : Column(
                          children: [
                            canvasPreview,
                            const SizedBox(height: 20),
                            controls,
                          ],
                        ),
                ),
              ),
            ),
    );
  }
}
