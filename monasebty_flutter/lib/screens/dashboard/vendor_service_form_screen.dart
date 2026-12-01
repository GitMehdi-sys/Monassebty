import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_config_provider.dart';
import '../../services/vendor_dashboard_service.dart';

class VendorServiceFormScreen extends StatefulWidget {
  final String? serviceId;

  const VendorServiceFormScreen({super.key, this.serviceId});

  @override
  State<VendorServiceFormScreen> createState() => _VendorServiceFormScreenState();
}

class _VendorServiceFormScreenState extends State<VendorServiceFormScreen> {
  late VendorDashboardService _service;
  bool _loading = false;
  bool _saving = false;

  String _category = 'Wedding Venues';
  String _city = 'Lahore';
  String _cancellationPolicy = 'Partially Refundable';
  String _venueType = 'Hall';
  String _cateringType = 'Internal';
  String _transmission = 'auto';

  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _mapCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _infoCtrl = TextEditingController();
  final _priceRangeCtrl = TextEditingController(text: '10000-50000');
  final _discountCtrl = TextEditingController(text: '0');
  final _hoursCtrl = TextEditingController(text: '10:00 AM - 8:00 PM');

  final List<String> _selectedDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  final List<({TextEditingController name, TextEditingController price, TextEditingController inclusions})>
      _packages = [];

  final List<VendorUploadFile> _photos = [];

  static const _categories = [
    'Wedding Venues',
    'Photographers',
    'Bridal Makeup',
    'Henna Artists',
    'Bridal Wear',
    'Car Rental',
  ];

  static const _cities = ['Lahore', 'Karachi', 'Islamabad'];
  static const _allDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _service = VendorDashboardService(context.read<AppConfigProvider>().apiClient);
    _addPackage(name: 'Standard Package', price: '25000', inclusions: 'Core wedding coverage');
    if (widget.serviceId != null) {
      _loadExisting();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _mapCtrl.dispose();
    _descCtrl.dispose();
    _infoCtrl.dispose();
    _priceRangeCtrl.dispose();
    _discountCtrl.dispose();
    _hoursCtrl.dispose();
    for (final p in _packages) {
      p.name.dispose();
      p.price.dispose();
      p.inclusions.dispose();
    }
    super.dispose();
  }

  void _addPackage({String name = '', String price = '', String inclusions = ''}) {
    _packages.add((
      name: TextEditingController(text: name),
      price: TextEditingController(text: price),
      inclusions: TextEditingController(text: inclusions),
    ));
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    try {
      final data = await _service.getServiceById(widget.serviceId!);
      if (!mounted) return;
      _category = _categories.contains(data['category']) ? data['category'] as String : _category;
      _city = _cities.contains(data['city']) ? data['city'] as String : _city;
      _nameCtrl.text = (data['name'] ?? '').toString();
      _addressCtrl.text = (data['address'] ?? '').toString();
      _mapCtrl.text = (data['location_map'] ?? '').toString();
      _descCtrl.text = (data['description'] ?? '').toString();
      _infoCtrl.text = (data['additional_info'] ?? '').toString();
      _priceRangeCtrl.text = (data['price_range'] ?? '1000-5000').toString();
      _discountCtrl.text = (data['discount'] ?? 0).toString();
      final avail = data['availability'] as Map? ?? {};
      _hoursCtrl.text = (avail['working_hours'] ?? '10:00 AM - 8:00 PM').toString();
      final days = (avail['working_days'] as List?)?.map((e) => e.toString()).toList() ?? [];
      if (days.isNotEmpty) {
        _selectedDays
          ..clear()
          ..addAll(days);
      }
      final pkgs = data['pricing_packages'] as List? ?? [];
      if (pkgs.isNotEmpty) {
        for (final p in _packages) {
          p.name.dispose();
          p.price.dispose();
          p.inclusions.dispose();
        }
        _packages.clear();
        for (final raw in pkgs) {
          final m = raw as Map;
          _addPackage(
            name: (m['name'] ?? '').toString(),
            price: (m['price'] ?? '').toString(),
            inclusions: (m['inclusions'] ?? '').toString(),
          );
        }
      }
      final details = data['details'] as Map? ?? {};
      if (details['cancellation_policy'] != null) {
        _cancellationPolicy = details['cancellation_policy'].toString();
      }
    } catch (e) {
      _snack(e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickPhotos() async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(maxWidth: 1600);
    if (files.isEmpty) return;
    final list = <VendorUploadFile>[];
    for (final f in files.take(5)) {
      final bytes = await f.readAsBytes();
      final lower = f.name.toLowerCase();
      list.add(VendorUploadFile(
        bytes: bytes,
        filename: f.name,
        mimeType: lower.endsWith('.png') ? 'image/png' : 'image/jpeg',
      ));
    }
    setState(() => _photos
      ..clear()
      ..addAll(list));
  }

  Future<void> _submit() async {
    if (widget.serviceId == null && _photos.isEmpty) {
      _snack('Please upload at least 1 photo (up to 5).', error: true);
      return;
    }
    if (!RegExp(r'^\d+-\d+$').hasMatch(_priceRangeCtrl.text.trim())) {
      _snack('Price range must match "min-max" e.g. 10000-50000', error: true);
      return;
    }

    setState(() => _saving = true);
    try {
      final details = <String, dynamic>{
        'cancellation_policy': _cancellationPolicy,
        'staff': ['Female', 'Male'],
      };
      if (_category == 'Wedding Venues') {
        details['venue_type'] = _venueType;
        details['catering_type'] = _cateringType;
        details['wheelchair_accessible'] = true;
      } else if (_category == 'Car Rental') {
        details['transmission'] = _transmission;
      }

      await _service.saveService(
        serviceId: widget.serviceId,
        photos: _photos,
        fields: {
          'category': _category,
          'name': _nameCtrl.text.trim(),
          'city': _city,
          'address': _addressCtrl.text.trim(),
          'location_map': _mapCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'additional_info': _infoCtrl.text.trim(),
          'price_range': _priceRangeCtrl.text.trim(),
          'discount': num.tryParse(_discountCtrl.text.trim()) ?? 0,
          'working_hours': _hoursCtrl.text.trim(),
          'working_days': _selectedDays,
          'pricing_packages': _packages
              .where((p) => p.name.text.trim().isNotEmpty)
              .map((p) => {
                    'name': p.name.text.trim(),
                    'price': num.tryParse(p.price.text.trim()) ?? 0,
                    'inclusions': p.inclusions.text.trim(),
                  })
              .toList(),
          'details': details,
        },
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
        title: Text(widget.serviceId == null ? 'Add Wedding Service' : 'Edit Wedding Service'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category *'),
                      items: _categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setState(() => _category = v ?? _category),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Service Title *'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _city,
                            decoration: const InputDecoration(labelText: 'City *'),
                            items: _cities
                                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) => setState(() => _city = v ?? _city),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _priceRangeCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Price Range (min-max) *',
                              hintText: '10000-50000',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _addressCtrl,
                      decoration: const InputDecoration(labelText: 'Address'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Description *'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _hoursCtrl,
                            decoration: const InputDecoration(labelText: 'Working Hours *'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _discountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Discount %'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Working Days', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _allDays.map((day) {
                        final selected = _selectedDays.contains(day);
                        return FilterChip(
                          label: Text(day.substring(0, 3)),
                          selected: selected,
                          onSelected: (v) => setState(() {
                            if (v) {
                              _selectedDays.add(day);
                            } else if (_selectedDays.length > 1) {
                              _selectedDays.remove(day);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _cancellationPolicy,
                      decoration: const InputDecoration(labelText: 'Cancellation Policy'),
                      items: const [
                        DropdownMenuItem(value: 'Non-refundable', child: Text('Non-refundable')),
                        DropdownMenuItem(
                            value: 'Partially Refundable', child: Text('Partially Refundable')),
                        DropdownMenuItem(value: 'Fully Refundable', child: Text('Fully Refundable')),
                      ],
                      onChanged: (v) =>
                          setState(() => _cancellationPolicy = v ?? _cancellationPolicy),
                    ),
                    if (_category == 'Wedding Venues') ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _venueType,
                              decoration: const InputDecoration(labelText: 'Venue Type'),
                              items: const ['Hall', 'Marquee', 'Banquet', 'Outdoor']
                                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                  .toList(),
                              onChanged: (v) => setState(() => _venueType = v ?? _venueType),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _cateringType,
                              decoration: const InputDecoration(labelText: 'Catering Type'),
                              items: const ['Internal', 'External']
                                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                  .toList(),
                              onChanged: (v) => setState(() => _cateringType = v ?? _cateringType),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_category == 'Car Rental') ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _transmission,
                        decoration: const InputDecoration(labelText: 'Transmission'),
                        items: const [
                          DropdownMenuItem(value: 'auto', child: Text('Automatic')),
                          DropdownMenuItem(value: 'manual', child: Text('Manual')),
                        ],
                        onChanged: (v) => setState(() => _transmission = v ?? _transmission),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Pricing Packages',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        TextButton.icon(
                          onPressed: () => setState(() => _addPackage()),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Package'),
                        ),
                      ],
                    ),
                    ...List.generate(_packages.length, (idx) {
                      final pkg = _packages[idx];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: TextField(
                                    controller: pkg.name,
                                    decoration: const InputDecoration(labelText: 'Package Name'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: pkg.price,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(labelText: 'Price'),
                                  ),
                                ),
                                if (_packages.length > 1)
                                  IconButton(
                                    onPressed: () => setState(() => _packages.removeAt(idx)),
                                    icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: pkg.inclusions,
                              decoration: const InputDecoration(labelText: 'Inclusions'),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: _pickPhotos,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(_photos.isEmpty
                          ? 'Select Service Photos (1 to 5 images)'
                          : '${_photos.length} photo(s) selected'),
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
                          : Text(widget.serviceId == null ? 'Publish Service' : 'Save Changes'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
