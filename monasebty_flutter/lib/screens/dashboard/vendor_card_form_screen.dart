import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_config_provider.dart';
import '../../services/vendor_dashboard_service.dart';

class VendorCardFormScreen extends StatefulWidget {
  final String? cardId;

  const VendorCardFormScreen({super.key, this.cardId});

  @override
  State<VendorCardFormScreen> createState() => _VendorCardFormScreenState();
}

class _VendorCardFormScreenState extends State<VendorCardFormScreen> {
  late VendorDashboardService _service;
  bool _loading = false;
  bool _saving = false;

  String _type = 'static';
  String _city = 'Lahore';
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController(text: '200');
  final _qtyCtrl = TextEditingController(text: '500');
  final _designTimeCtrl = TextEditingController(text: '3 days');
  final _dimensionsCtrl = TextEditingController(text: '5 x 7 inches');
  final _formatsCtrl = TextEditingController(text: 'Printed, Digital');
  final _descCtrl = TextEditingController();
  VendorUploadFile? _frontImage;

  static const _cities = ['Lahore', 'Karachi', 'Islamabad'];

  @override
  void initState() {
    super.initState();
    _service = VendorDashboardService(context.read<AppConfigProvider>().apiClient);
    if (widget.cardId != null) {
      _loadExisting();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    _designTimeCtrl.dispose();
    _dimensionsCtrl.dispose();
    _formatsCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    try {
      final card = await _service.getCardById(widget.cardId!);
      if (!mounted) return;
      _type = (card['type'] ?? 'static').toString();
      _city = _cities.contains(card['city']) ? card['city'] as String : _city;
      _nameCtrl.text = (card['name'] ?? '').toString();
      _priceCtrl.text = (card['price_per_card'] ?? 200).toString();
      _qtyCtrl.text = (card['quantity_available'] ?? 100).toString();
      _designTimeCtrl.text = (card['design_time'] ?? '3 days').toString();
      _dimensionsCtrl.text = (card['dimensions'] ?? '5 x 7 inches').toString();
      final fmt = (card['format'] as List?)?.map((e) => e.toString()).join(', ') ?? 'Printed';
      _formatsCtrl.text = fmt;
      _descCtrl.text = (card['description'] ?? '').toString();
    } catch (e) {
      _snack(e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1600);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    final lower = picked.name.toLowerCase();
    setState(() {
      _frontImage = VendorUploadFile(
        bytes: bytes,
        filename: picked.name,
        mimeType: lower.endsWith('.png') ? 'image/png' : 'image/jpeg',
      );
    });
  }

  Future<void> _submit() async {
    if (widget.cardId == null && _type == 'static' && _frontImage == null) {
      _snack('Front image is required for static wedding cards.', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final formats = _formatsCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final fields = <String, dynamic>{
        'type': _type,
        'name': _nameCtrl.text.trim(),
        'price_per_card': num.tryParse(_priceCtrl.text.trim()) ?? 200,
        'quantity_available': int.tryParse(_qtyCtrl.text.trim()) ?? 100,
        'city': _city,
        'format': formats.isEmpty ? ['Printed'] : formats,
        'design_time': _designTimeCtrl.text.trim(),
        'dimensions': _dimensionsCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
      };

      if (_type == 'editable') {
        fields['settings'] = {
          'width': 800,
          'height': 600,
          'canvasJSON': {'version': '6.0.0', 'objects': []},
        };
      }

      await _service.saveCard(
        cardId: widget.cardId,
        fields: fields,
        frontImage: _frontImage,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _snack(e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cardId == null ? 'Add Wedding Card' : 'Edit Wedding Card'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _type,
                      decoration: const InputDecoration(labelText: 'Card Type *'),
                      items: const [
                        DropdownMenuItem(value: 'static', child: Text('Static (Front image)')),
                        DropdownMenuItem(value: 'editable', child: Text('Editable Studio Template')),
                      ],
                      onChanged: (v) => setState(() => _type = v ?? _type),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Card Name *'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Price Per Card *'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _qtyCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Quantity Available *'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _city,
                      decoration: const InputDecoration(labelText: 'City *'),
                      items: _cities
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setState(() => _city = v ?? _city),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _formatsCtrl,
                      decoration: const InputDecoration(labelText: 'Formats (comma separated) *'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _designTimeCtrl,
                            decoration: const InputDecoration(labelText: 'Design Time *'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _dimensionsCtrl,
                            decoration: const InputDecoration(labelText: 'Dimensions'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.image_outlined),
                      label: Text(_frontImage?.filename ?? 'Upload Card Front Image'),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _saving ? null : _submit,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(widget.cardId == null ? 'Publish Card' : 'Save Card'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
