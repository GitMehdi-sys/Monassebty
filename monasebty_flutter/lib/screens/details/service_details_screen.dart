import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/laayoune_directory.dart';
import '../../models/listing_model.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/estimate_provider.dart';
import '../../providers/shortlist_provider.dart';
import '../../services/user_dashboard_service.dart';
import '../../widgets/status_badge.dart';

class ServiceDetailsScreen extends StatefulWidget {
  final ListingItem listing;
  final VoidCallback onRequireSignIn;

  const ServiceDetailsScreen({
    super.key,
    required this.listing,
    required this.onRequireSignIn,
  });

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  bool _loading = true;
  String? _error;
  ServiceDetail? _service;
  ListingItem? _betaListing;

  int _activePhotoIndex = 0;
  int _selectedPackageIndex = 0;
  int _quantity = 1;
  DateTime? _eventDate;
  DateTime? _rentalEndDate;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    if (widget.listing.isLocalBeta) {
      setState(() {
        _betaListing = LaayouneDirectory.findVendor(widget.listing.id) ?? widget.listing;
        _loading = false;
      });
      return;
    }

    final config = context.read<AppConfigProvider>();
    try {
      final detail = await config.publicService.getServiceDetails(widget.listing.id);
      if (!mounted) return;
      setState(() {
        _service = detail;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final local = LaayouneDirectory.findVendor(widget.listing.id);
      if (local != null && config.allowBetaFallback) {
        setState(() {
          _betaListing = local;
          _loading = false;
        });
      } else {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _pickDate({required bool isEnd}) async {
    final now = DateTime.now();
    final initial = isEnd
        ? (_rentalEndDate ?? (_eventDate ?? now).add(const Duration(days: 1)))
        : (_eventDate ?? now.add(const Duration(days: 7)));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isEnd) {
          _rentalEndDate = picked;
        } else {
          _eventDate = picked;
          if (_rentalEndDate != null && _rentalEndDate!.isBefore(picked)) {
            _rentalEndDate = picked.add(const Duration(days: 1));
          }
        }
      });
    }
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _checkAvailability() async {
    final s = _service;
    if (s == null) return;
    if (s.isRental && (_eventDate == null || _rentalEndDate == null)) {
      _showSnack('Select both rental start and end dates.', error: true);
      return;
    }
    if (!s.isRental && _eventDate == null) {
      _showSnack('Please select an event date first.', error: true);
      return;
    }

    setState(() => _submitting = true);
    try {
      final config = context.read<AppConfigProvider>();
      final pkgId = s.pricingPackages.isNotEmpty
          ? s.pricingPackages[_selectedPackageIndex].id
          : null;
      final link = await config.publicService.checkServiceAvailability(
        s.id,
        date: s.isRental ? null : _fmtDate(_eventDate!),
        startDate: s.isRental ? _fmtDate(_eventDate!) : null,
        endDate: s.isRental ? _fmtDate(_rentalEndDate!) : null,
        packageId: pkgId,
        quantity: _quantity,
      );
      if (link.isNotEmpty) {
        await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
      } else {
        _showSnack('Availability link generated.');
      }
    } catch (e) {
      _showSnack(e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _addToEstimate() async {
    final s = _service;
    if (s == null) return;
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) {
      _showSnack('Please sign in to save items to your estimate.', error: true);
      widget.onRequireSignIn();
      return;
    }
    if (s.pricingPackages.isEmpty) {
      _showSnack('This service has no pricing packages yet.', error: true);
      return;
    }

    setState(() => _submitting = true);
    final estimate = context.read<EstimateProvider>();
    final pkg = s.pricingPackages[_selectedPackageIndex];
    final ok = await estimate.addService(
      serviceId: s.id,
      packageId: pkg.id,
      quantity: s.category == 'Wedding Venues' ? _quantity : 1,
    );
    if (mounted) {
      setState(() => _submitting = false);
      _showSnack(
        ok ? '${s.name} added to your wedding estimate.' : (estimate.error ?? 'Failed to add'),
        error: !ok,
      );
    }
  }

  Future<void> _bookNow() async {
    final s = _service;
    if (s == null) return;
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) {
      _showSnack('Please sign in to request a booking.', error: true);
      widget.onRequireSignIn();
      return;
    }
    if (s.pricingPackages.isEmpty) {
      _showSnack('Please choose a pricing package.', error: true);
      return;
    }
    if (_eventDate == null || (s.isRental && _rentalEndDate == null)) {
      _showSnack('Please select your event date(s).', error: true);
      return;
    }

    setState(() => _submitting = true);
    try {
      final config = context.read<AppConfigProvider>();
      final userService = UserDashboardService(config.apiClient);
      final pkg = s.pricingPackages[_selectedPackageIndex];
      final msg = await userService.createBooking(
        serviceId: s.id,
        packageId: pkg.id,
        dateTime: _eventDate!.toIso8601String(),
        endDate: s.isRental ? _rentalEndDate!.toIso8601String() : null,
        quantity: s.category == 'Wedding Venues' ? _quantity : 1,
      );
      _showSnack(msg);
    } catch (e) {
      _showSnack(e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSnack(String msg, {bool error = false}) {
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
    final shortlist = context.watch<ShortlistProvider>();
    final isSaved = shortlist.isSaved(widget.listing.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(_service?.name ?? _betaListing?.title ?? widget.listing.title),
        actions: [
          IconButton(
            tooltip: isSaved ? 'Remove from shortlist' : 'Save to shortlist',
            onPressed: () => shortlist.toggle(widget.listing),
            icon: Icon(
              isSaved ? Icons.favorite : Icons.favorite_border,
              color: isSaved ? AppColors.danger : AppColors.forest,
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: EmptyStateCard(
                    icon: Icons.error_outline,
                    title: 'Service unavailable',
                    subtitle: _error!,
                    actionLabel: 'Retry',
                    onAction: _loadDetails,
                  ),
                )
              : _betaListing != null
                  ? _buildBetaView(loc, _betaListing!)
                  : _buildLiveServiceView(loc, _service!),
    );
  }

  Widget _buildBetaView(LocaleProvider loc, ListingItem item) {
    final inspiration = LaayouneDirectory.weddingInspiration[item.id];
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: ListView(
          padding: EdgeInsets.all(isWide ? 32 : 16),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: isWide ? 16 / 7 : 4 / 3,
                child: Image.asset(
                  inspiration?.assetPath ??
                      LaayouneDirectory.fallbackImageForCategory(item.category),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            if (inspiration != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.photo_camera_outlined, size: 14, color: AppColors.muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Inspiration photo: ${inspiration.credit}',
                      style: const TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                '${loc.t(item.category)} · ${item.city}',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.title,
              style: AppTheme.displayStyle(loc.locale, fontSize: isWide ? 42 : 32),
            ),
            const SizedBox(height: 12),
            Text(
              loc.tVendor(item.id, 'description', item.description),
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Public Record & Contact',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  _infoRow(
                    Icons.location_on_outlined,
                    'Address',
                    loc.tVendor(item.id, 'address', item.address) .isEmpty
                        ? loc.t('Laayoune · Street address not published in our source')
                        : loc.tVendor(item.id, 'address', item.address),
                  ),
                  const SizedBox(height: 10),
                  _infoRow(
                    Icons.phone_outlined,
                    'Phone',
                    item.phone ?? loc.t('Phone not published'),
                  ),
                  const SizedBox(height: 10),
                  _infoRow(
                    Icons.source_outlined,
                    'Source',
                    '${item.sourceName ?? 'Directory'} (checked ${item.checkedAt ?? '2026-11-05'})',
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      loc.tVendor(item.id, 'confirmationNote', item.confirmationNote),
                      style: const TextStyle(fontSize: 13.5, color: AppColors.muted),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (item.phone != null)
                        ElevatedButton.icon(
                          onPressed: () => launchUrl(Uri.parse('tel:${item.phone}')),
                          icon: const Icon(Icons.call, size: 18),
                          label: Text('Call ${item.phone}'),
                        ),
                      if (item.phone != null)
                        OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: item.phone!));
                            _showSnack('Phone number copied.');
                          },
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text('Copy Phone'),
                        ),
                      if (item.sourceUrl != null)
                        OutlinedButton.icon(
                          onPressed: () => launchUrl(
                            Uri.parse(item.sourceUrl!),
                            mode: LaunchMode.externalApplication,
                          ),
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: const Text('Open Public Source'),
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

  Widget _buildLiveServiceView(LocaleProvider loc, ServiceDetail s) {
    final config = context.read<AppConfigProvider>();
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 960;
    final photos = s.photos.map((p) => config.apiClient.resolveMediaUrl(p)).toList();

    final gallery = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (photos.isNotEmpty)
              Image.network(
                photos[_activePhotoIndex % photos.length],
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Image.asset(
                  LaayouneDirectory.fallbackImageForCategory(s.category),
                  fit: BoxFit.cover,
                ),
              )
            else
              Image.asset(
                LaayouneDirectory.fallbackImageForCategory(s.category),
                fit: BoxFit.cover,
              ),
            if (s.discount > 0)
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${s.discount}% OFF',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    final mainColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        gallery,
        if (photos.length > 1) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 68,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, idx) => GestureDetector(
                onTap: () => setState(() => _activePhotoIndex = idx),
                child: Container(
                  width: 90,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: idx == _activePhotoIndex ? AppColors.forest : AppColors.border,
                      width: idx == _activePhotoIndex ? 2.5 : 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(photos[idx], fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(label: Text(loc.t(s.category))),
            Chip(label: Text(s.city)),
            if (s.avgRating > 0)
              Chip(
                avatar: const Icon(Icons.star, size: 16, color: AppColors.gold),
                label: Text('${s.avgRating} (${s.reviewCount})'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(s.name, style: AppTheme.displayStyle(loc.locale, fontSize: 34)),
        const SizedBox(height: 4),
        Text(
          'By ${s.vendorName} · Range: ${s.priceRange} MAD',
          style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        Text(s.description, style: const TextStyle(fontSize: 15.5, height: 1.55)),
        if (s.additionalInfo.isNotEmpty) ...[
          const SizedBox(height: 12),
          ...s.additionalInfo.map((info) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $info', style: const TextStyle(color: AppColors.muted)),
              )),
        ],
        const SizedBox(height: 22),
        if (s.pricingPackages.isNotEmpty) ...[
          Text(
            loc.t('Pricing Packages'),
            style: AppTheme.displayStyle(loc.locale, fontSize: 26),
          ),
          const SizedBox(height: 10),
          ...List.generate(s.pricingPackages.length, (idx) {
            final pkg = s.pricingPackages[idx];
            final selected = idx == _selectedPackageIndex;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => setState(() => _selectedPackageIndex = idx),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.surface : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? AppColors.forest : AppColors.border,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: selected ? AppColors.forest : AppColors.muted,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(pkg.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                            if (pkg.inclusions.isNotEmpty)
                              Text(pkg.inclusions,
                                  style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                          ],
                        ),
                      ),
                      Text(
                        loc.formatMoney(pkg.price),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppColors.forest,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
        const SizedBox(height: 18),
        if (s.details.isNotEmpty) ...[
          Text(
            loc.t('Specifications'),
            style: AppTheme.displayStyle(loc.locale, fontSize: 24),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: s.details.entries.where((e) => e.value != null).map((e) {
                final val = e.value is List ? (e.value as List).join(', ') : e.value.toString();
                if (val.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          e.key.replaceAll('_', ' ').toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(val, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        const SizedBox(height: 22),
        Text(
          '${loc.t('Reviews')} (${s.reviews.length})',
          style: AppTheme.displayStyle(loc.locale, fontSize: 26),
        ),
        const SizedBox(height: 10),
        if (s.reviews.isEmpty)
          const Text('No reviews yet.', style: TextStyle(color: AppColors.muted))
        else
          ...s.reviews.map((r) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(r.user, style: const TextStyle(fontWeight: FontWeight.w700)),
                        Row(
                          children: List.generate(
                            r.stars,
                            (_) => const Icon(Icons.star, size: 15, color: AppColors.gold),
                          ),
                        ),
                      ],
                    ),
                    if (r.comment.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(r.comment),
                    ],
                  ],
                ),
              )),
      ],
    );

    final bookingCard = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            loc.t('Book or Check Availability'),
            style: AppTheme.displayStyle(loc.locale, fontSize: 24),
          ),
          const SizedBox(height: 6),
          if (s.workingHours.isNotEmpty)
            Text(
              'Hours: ${s.workingHours}',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => _pickDate(isEnd: false),
            icon: const Icon(Icons.calendar_today, size: 17),
            label: Text(
              _eventDate == null
                  ? (s.isRental ? 'Select Rental Start Date' : 'Select Event Date')
                  : _fmtDate(_eventDate!),
            ),
          ),
          if (s.isRental) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _pickDate(isEnd: true),
              icon: const Icon(Icons.event, size: 17),
              label: Text(
                _rentalEndDate == null ? 'Select Rental End Date' : _fmtDate(_rentalEndDate!),
              ),
            ),
          ],
          if (s.category == 'Wedding Venues') ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Guests / Units:', style: TextStyle(fontWeight: FontWeight.w700)),
                Row(
                  children: [
                    IconButton(
                      onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$_quantity', style: const TextStyle(fontWeight: FontWeight.w800)),
                    IconButton(
                      onPressed: () => setState(() => _quantity++),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _submitting ? null : _bookNow,
            icon: const Icon(Icons.check_circle_outline, size: 18),
            label: Text(loc.t('Request Booking')),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _submitting ? null : _addToEstimate,
            icon: const Icon(Icons.calculate_outlined, size: 18),
            label: Text(loc.t('Add to Estimate')),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: _submitting ? null : _checkAvailability,
            icon: const Icon(Icons.chat_outlined, size: 18),
            label: Text(loc.t('Check Availability via WhatsApp')),
          ),
        ],
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isWide ? 32 : 16),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: mainColumn),
                    const SizedBox(width: 28),
                    Expanded(flex: 4, child: bookingCard),
                  ],
                )
              : Column(
                  children: [
                    mainColumn,
                    const SizedBox(height: 24),
                    bookingCard,
                  ],
                ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.forest),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}
