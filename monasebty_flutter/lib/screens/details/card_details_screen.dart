import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/laayoune_directory.dart';
import '../../models/listing_model.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/estimate_provider.dart';
import '../../services/user_dashboard_service.dart';
import '../../widgets/status_badge.dart';
import 'card_editor_screen.dart';

class CardDetailsScreen extends StatefulWidget {
  final ListingItem listing;
  final VoidCallback onRequireSignIn;

  const CardDetailsScreen({
    super.key,
    required this.listing,
    required this.onRequireSignIn,
  });

  @override
  State<CardDetailsScreen> createState() => _CardDetailsScreenState();
}

class _CardDetailsScreenState extends State<CardDetailsScreen> {
  bool _loading = true;
  String? _error;
  CardDetail? _card;
  int _quantity = 25;
  DateTime? _deliveryDate;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final config = context.read<AppConfigProvider>();
    try {
      final card = await config.publicService.getCardDetails(widget.listing.id);
      if (!mounted) return;
      setState(() {
        _card = card;
        if (card.quantityAvailable > 0 && _quantity > card.quantityAvailable) {
          _quantity = card.quantityAvailable;
        }
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _deliveryDate = picked);
    }
  }

  Future<void> _addToEstimate() async {
    final c = _card;
    if (c == null) return;
    if (!context.read<AuthProvider>().isAuthenticated) {
      _snack('Please sign in to add cards to your estimate.', error: true);
      widget.onRequireSignIn();
      return;
    }
    setState(() => _submitting = true);
    final est = context.read<EstimateProvider>();
    final ok = await est.addCard(cardId: c.id, quantity: _quantity);
    if (mounted) {
      setState(() => _submitting = false);
      _snack(
        ok ? '${c.name} added to estimate.' : (est.error ?? 'Failed'),
        error: !ok,
      );
    }
  }

  Future<void> _bookCard() async {
    final c = _card;
    if (c == null) return;
    if (!context.read<AuthProvider>().isAuthenticated) {
      _snack('Please sign in to book cards.', error: true);
      widget.onRequireSignIn();
      return;
    }
    if (_deliveryDate == null) {
      _snack('Select a delivery date.', error: true);
      return;
    }
    setState(() => _submitting = true);
    try {
      final config = context.read<AppConfigProvider>();
      final userSvc = UserDashboardService(config.apiClient);
      final msg = await userSvc.createBooking(
        cardTemplateId: c.id,
        dateTime: _deliveryDate!.toIso8601String(),
        quantity: _quantity,
      );
      _snack(msg);
    } catch (e) {
      _snack(e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _checkAvailability() async {
    final c = _card;
    if (c == null) return;
    if (_deliveryDate == null) {
      _snack('Select a delivery date first.', error: true);
      return;
    }
    setState(() => _submitting = true);
    try {
      final config = context.read<AppConfigProvider>();
      final link = await config.publicService.checkCardAvailability(
        c.id,
        date: _deliveryDate!.toIso8601String(),
        quantity: _quantity,
      );
      if (link.isNotEmpty) {
        await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      _snack(e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: error ? AppColors.danger : AppColors.forest,
        content: Text(msg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final config = context.read<AppConfigProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(_card?.name ?? widget.listing.title)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: EmptyStateCard(
                    icon: Icons.error_outline,
                    title: 'Card template unavailable',
                    subtitle: _error!,
                    actionLabel: 'Retry',
                    onAction: _load,
                  ),
                )
              : _buildBody(loc, config, _card!),
    );
  }

  Widget _buildBody(LocaleProvider loc, AppConfigProvider config, CardDetail c) {
    final imgUrl = c.frontImage.isNotEmpty
        ? config.apiClient.resolveMediaUrl(c.frontImage)
        : '';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: imgUrl.isNotEmpty
                    ? Image.network(
                        imgUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Image.asset(
                          LaayouneDirectory.fallbackImageForCategory('Wedding Cards'),
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.asset(
                        LaayouneDirectory.fallbackImageForCategory('Wedding Cards'),
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(c.type.toUpperCase())),
                Chip(label: Text(c.city)),
                ...c.format.map((f) => Chip(label: Text(f))),
              ],
            ),
            const SizedBox(height: 10),
            Text(c.name, style: AppTheme.displayStyle(loc.locale, fontSize: 34)),
            const SizedBox(height: 4),
            Text(
              'By ${c.vendorName} · ${loc.formatMoney(c.pricePerCard)} / card · ${c.quantityAvailable} available',
              style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            if (c.description.isNotEmpty)
              Text(c.description, style: const TextStyle(fontSize: 15.5, height: 1.5)),
            const SizedBox(height: 18),
            if (c.isEditable)
              Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.brush_outlined, color: AppColors.forest, size: 28),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Interactive Card Studio Available',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Customize couple names, wedding date, venue, typography, and colors in real time.',
                            style: TextStyle(fontSize: 13, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CardEditorScreen(
                              cardId: c.id,
                              fallbackTitle: c.name,
                              fallbackImageUrl: imgUrl,
                            ),
                          ),
                        );
                      },
                      child: const Text('Customize Card'),
                    ),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Order Details', style: AppTheme.displayStyle(loc.locale, fontSize: 24)),
                  const SizedBox(height: 10),
                  if (c.dimensions.isNotEmpty)
                    Text('Dimensions: ${c.dimensions} · Design time: ${c.designTime}',
                        style: const TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Quantity', style: TextStyle(fontWeight: FontWeight.w700)),
                      Row(
                        children: [
                          IconButton(
                            onPressed: _quantity > 1
                                ? () => setState(() => _quantity = (_quantity - 5).clamp(1, 10000))
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('$_quantity', style: const TextStyle(fontWeight: FontWeight.w800)),
                          IconButton(
                            onPressed: _quantity < c.quantityAvailable
                                ? () => setState(() =>
                                    _quantity = (_quantity + 5).clamp(1, c.quantityAvailable))
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today, size: 17),
                    label: Text(
                      _deliveryDate == null
                          ? 'Select Delivery Date'
                          : '${_deliveryDate!.year}-${_deliveryDate!.month.toString().padLeft(2, '0')}-${_deliveryDate!.day.toString().padLeft(2, '0')}',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Total: ${loc.formatMoney(c.pricePerCard * _quantity)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _submitting ? null : _bookCard,
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: const Text('Book Cards'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _submitting ? null : _addToEstimate,
                        icon: const Icon(Icons.calculate_outlined, size: 18),
                        label: const Text('Add to Estimate'),
                      ),
                      TextButton.icon(
                        onPressed: _submitting ? null : _checkAvailability,
                        icon: const Icon(Icons.chat_outlined, size: 18),
                        label: const Text('WhatsApp Inquiry'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
