import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/dashboard_models.dart';
import '../../models/listing_model.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/vendor_dashboard_service.dart';
import '../../widgets/status_badge.dart';
import 'vendor_card_form_screen.dart';
import 'vendor_service_form_screen.dart';

class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  late VendorDashboardService _service;

  bool _loading = true;
  String? _error;

  VendorStats _stats = const VendorStats();
  List<Map<String, dynamic>> _services = [];
  PaginationMeta _srvPag = const PaginationMeta();
  List<Map<String, dynamic>> _cards = [];
  PaginationMeta _cardPag = const PaginationMeta();
  List<BookingModel> _bookings = [];
  PaginationMeta _bookPag = const PaginationMeta();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _service = VendorDashboardService(context.read<AppConfigProvider>().apiClient);
    _loadAll();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll({int srvPage = 1, int cardPage = 1, int bookPage = 1}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _service.getStats(),
        _service.getServices(page: srvPage, limit: 5),
        _service.getCards(page: cardPage, limit: 5),
        _service.getBookings(page: bookPage, limit: 5),
      ]);
      if (!mounted) return;
      final sRes = results[1] as ({List<Map<String, dynamic>> data, PaginationMeta pagination});
      final cRes = results[2] as ({List<Map<String, dynamic>> data, PaginationMeta pagination});
      final bRes = results[3] as ({List<BookingModel> data, PaginationMeta pagination});

      setState(() {
        _stats = results[0] as VendorStats;
        _services = sRes.data;
        _srvPag = sRes.pagination;
        _cards = cRes.data;
        _cardPag = cRes.pagination;
        _bookings = bRes.data;
        _bookPag = bRes.pagination;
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

  Future<void> _openServiceForm([String? id]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => VendorServiceFormScreen(serviceId: id)),
    );
    if (changed == true) _loadAll(srvPage: _srvPag.page);
  }

  Future<void> _openCardForm([String? id]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => VendorCardFormScreen(cardId: id)),
    );
    if (changed == true) _loadAll(cardPage: _cardPag.page);
  }

  Future<void> _deleteItem(String type, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete $type?'),
        content: const Text('This action cannot be undone if there are no active bookings.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      if (type == 'service') {
        await _service.deleteService(id);
      } else {
        await _service.deleteCard(id);
      }
      _snack('Deleted successfully.');
      _loadAll();
    } catch (e) {
      _snack(e.toString(), error: true);
    }
  }

  Future<void> _updateBookingStatus(BookingModel b, String status) async {
    try {
      await _service.updateBookingStatus(b.bookingId, status);
      _snack('Booking marked $status.');
      _loadAll(bookPage: _bookPag.page);
    } catch (e) {
      _snack(e.toString(), error: true);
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
    final loc = context.watch<LocaleProvider>();
    final auth = context.watch<AuthProvider>();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vendor Studio · ${auth.user?.displayName ?? ''}',
                          style: AppTheme.displayStyle(loc.locale, fontSize: 30),
                        ),
                        const Text(
                          'Manage services, wedding cards, and bookings',
                          style: TextStyle(color: AppColors.muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openServiceForm(),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('New Service'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => _openCardForm(),
                    icon: const Icon(Icons.mail_outline, size: 18),
                    label: const Text('New Card'),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Logout',
                    onPressed: () => auth.logout(),
                    icon: const Icon(Icons.logout),
                  ),
                ],
              ),
            ),
            TabBar(
              controller: _tabCtrl,
              isScrollable: true,
              labelColor: AppColors.forest,
              unselectedLabelColor: AppColors.muted,
              indicatorColor: AppColors.forest,
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Services'),
                Tab(text: 'Wedding Cards'),
                Tab(text: 'Bookings'),
              ],
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: EmptyStateCard(
                            icon: Icons.error_outline,
                            title: 'Vendor dashboard error',
                            subtitle: _error!,
                            actionLabel: 'Retry',
                            onAction: () => _loadAll(),
                          ),
                        )
                      : TabBarView(
                          controller: _tabCtrl,
                          children: [
                            _buildOverview(loc),
                            _buildServices(),
                            _buildCards(loc),
                            _buildBookings(loc),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverview(LocaleProvider loc) {
    final kpis = [
      (label: 'Services (${_stats.publishedServices} live)', value: '${_stats.totalServices}', icon: Icons.design_services_outlined),
      (label: 'Card Templates (${_stats.publishedCards} live)', value: '${_stats.totalCards}', icon: Icons.mail_outline),
      (label: 'Bookings (${_stats.pendingBookings} pending)', value: '${_stats.totalBookings}', icon: Icons.event_available),
      (label: 'Completed Earnings', value: loc.formatMoney(_stats.earnings), icon: Icons.payments_outlined),
    ];

    return RefreshIndicator(
      onRefresh: () => _loadAll(),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: kpis
                .map((k) => SizedBox(
                      width: 260,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(k.icon, color: AppColors.forest),
                            const SizedBox(height: 10),
                            Text(
                              k.value,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.forest,
                              ),
                            ),
                            Text(k.label, style: const TextStyle(color: AppColors.muted)),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildServices() {
    if (_services.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: EmptyStateCard(
          icon: Icons.storefront_outlined,
          title: 'No services published yet',
          subtitle: 'Create your first wedding service listing to receive bookings.',
          actionLabel: 'Add Service',
          onAction: () => _openServiceForm(),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ..._services.map((s) {
          final id = (s['_id'] ?? '').toString();
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((s['name'] ?? '').toString(),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(
                        '${s['category']} · ${s['city']} · Range: ${s['price_range']} MAD',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: (s['status'] ?? 'pending').toString()),
                IconButton(
                  tooltip: 'Edit',
                  onPressed: () => _openServiceForm(id),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: () => _deleteItem('service', id),
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                ),
              ],
            ),
          );
        }),
        PaginationBar(
          page: _srvPag.page,
          totalPages: _srvPag.pages,
          onPageChanged: (p) => _loadAll(srvPage: p),
        ),
      ],
    );
  }

  Widget _buildCards(LocaleProvider loc) {
    if (_cards.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: EmptyStateCard(
          icon: Icons.mail_outline,
          title: 'No card templates yet',
          subtitle: 'Upload static or editable wedding card templates for couples.',
          actionLabel: 'Add Card Template',
          onAction: () => _openCardForm(),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ..._cards.map((c) {
          final id = (c['_id'] ?? '').toString();
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((c['name'] ?? 'Card Template').toString(),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(
                        '${c['type']} · ${c['city']} · ${loc.formatMoney((c['price_per_card'] as num?) ?? 0)} / card',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: (c['status'] ?? 'pending').toString()),
                IconButton(
                  onPressed: () => _openCardForm(id),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  onPressed: () => _deleteItem('card', id),
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                ),
              ],
            ),
          );
        }),
        PaginationBar(
          page: _cardPag.page,
          totalPages: _cardPag.pages,
          onPageChanged: (p) => _loadAll(cardPage: p),
        ),
      ],
    );
  }

  Widget _buildBookings(LocaleProvider loc) {
    if (_bookings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: EmptyStateCard(
          icon: Icons.event_available,
          title: 'No incoming bookings',
          subtitle: 'Customer booking requests will appear here.',
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ..._bookings.map((b) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(b.name,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      ),
                      StatusBadge(status: b.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Client: ${b.userName} (${b.userPhone}) · Date: ${b.date.split('T').first} · ${loc.formatMoney(b.price)}',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (b.status == 'pending')
                        ElevatedButton(
                          onPressed: () => _updateBookingStatus(b, 'confirmed'),
                          child: const Text('Confirm'),
                        ),
                      if (b.status == 'confirmed')
                        ElevatedButton(
                          onPressed: () => _updateBookingStatus(b, 'completed'),
                          child: const Text('Mark Completed'),
                        ),
                      if (b.status == 'pending' || b.status == 'confirmed')
                        OutlinedButton(
                          onPressed: () => _updateBookingStatus(b, 'canceled'),
                          style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
                          child: const Text('Cancel'),
                        ),
                    ],
                  ),
                ],
              ),
            )),
        PaginationBar(
          page: _bookPag.page,
          totalPages: _bookPag.pages,
          onPageChanged: (p) => _loadAll(bookPage: p),
        ),
      ],
    );
  }
}
