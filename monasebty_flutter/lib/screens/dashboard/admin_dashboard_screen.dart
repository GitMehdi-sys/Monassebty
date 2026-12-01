import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/dashboard_models.dart';
import '../../models/listing_model.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_dashboard_service.dart';
import '../../widgets/status_badge.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  late AdminDashboardService _service;

  bool _loading = true;
  String? _error;

  AdminStats _stats = const AdminStats();
  final Map<String, List<Map<String, dynamic>>> _lists = {
    'vendor-requests': [],
    'services': [],
    'cards': [],
    'bookings': [],
    'reviews': [],
    'users': [],
  };
  final Map<String, PaginationMeta> _pags = {
    'vendor-requests': const PaginationMeta(),
    'services': const PaginationMeta(),
    'cards': const PaginationMeta(),
    'bookings': const PaginationMeta(),
    'reviews': const PaginationMeta(),
    'users': const PaginationMeta(),
  };

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 7, vsync: this);
    _service = AdminDashboardService(context.read<AppConfigProvider>().apiClient);
    _loadAll();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final stats = await _service.getStats();
      final results = await Future.wait([
        _service.getList('vendor-requests', page: _pags['vendor-requests']!.page),
        _service.getList('services', page: _pags['services']!.page),
        _service.getList('cards', page: _pags['cards']!.page),
        _service.getList('bookings', page: _pags['bookings']!.page),
        _service.getList('reviews', page: _pags['reviews']!.page),
        _service.getList('users', page: _pags['users']!.page),
      ]);
      if (!mounted) return;
      final keys = ['vendor-requests', 'services', 'cards', 'bookings', 'reviews', 'users'];
      for (var i = 0; i < keys.length; i++) {
        _lists[keys[i]] = results[i].data;
        _pags[keys[i]] = results[i].pagination;
      }
      setState(() {
        _stats = stats;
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

  Future<void> _loadTab(String key, int page) async {
    try {
      final res = await _service.getList(key, page: page);
      if (!mounted) return;
      setState(() {
        _lists[key] = res.data;
        _pags[key] = res.pagination;
      });
    } catch (e) {
      _snack(e.toString(), error: true);
    }
  }

  Future<void> _runModeration(Future<void> Function() fn, String successMsg) async {
    try {
      await fn();
      _snack(successMsg);
      _loadAll();
    } catch (e) {
      _snack(e.toString(), error: true);
    }
  }

  Future<void> _inspectDetail(String resource, String id, String title) async {
    try {
      final detail = await _service.getDetail(resource, id);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: detail.entries
                    .map((e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text('${e.key}: ${e.value}'),
                        ))
                    .toList(),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ],
        ),
      );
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
        constraints: const BoxConstraints(maxWidth: 1220),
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
                          'Admin Control Panel',
                          style: AppTheme.displayStyle(loc.locale, fontSize: 30),
                        ),
                        Text(
                          'Signed in as ${auth.user?.username ?? 'Admin'} (${auth.user?.role ?? ''})',
                          style: const TextStyle(color: AppColors.muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh',
                    onPressed: _loadAll,
                    icon: const Icon(Icons.refresh),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => auth.logout(),
                    icon: const Icon(Icons.logout, size: 17),
                    label: const Text('Logout'),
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
              tabs: [
                const Tab(text: 'Overview'),
                Tab(text: 'Vendor Requests (${_stats.pendingVendorRequests})'),
                Tab(text: 'Services (${_stats.pendingServices})'),
                Tab(text: 'Cards (${_stats.pendingCards})'),
                const Tab(text: 'Bookings'),
                const Tab(text: 'Reviews'),
                const Tab(text: 'Users'),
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
                            title: 'Admin console error',
                            subtitle: _error!,
                            actionLabel: 'Retry',
                            onAction: _loadAll,
                          ),
                        )
                      : TabBarView(
                          controller: _tabCtrl,
                          children: [
                            _buildOverview(),
                            _buildVendorRequests(),
                            _buildServices(),
                            _buildCards(),
                            _buildBookings(loc),
                            _buildReviews(),
                            _buildUsers(),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverview() {
    final metrics = [
      (label: 'Pending Actions', value: '${_stats.pendingActions}', icon: Icons.pending_actions),
      (label: 'Vendor Requests', value: '${_stats.pendingVendorRequests}', icon: Icons.storefront),
      (label: 'Services (${_stats.publishedServices} live)', value: '${_stats.totalServices}', icon: Icons.design_services),
      (label: 'Cards (${_stats.publishedCards} live)', value: '${_stats.totalCards}', icon: Icons.mail_outline),
      (label: 'Bookings (${_stats.confirmedBookings} confirmed)', value: '${_stats.totalBookings}', icon: Icons.event_available),
      (label: 'Users / Vendors', value: '${_stats.totalUsers} / ${_stats.totalVendors}', icon: Icons.people_outline),
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: metrics
              .map((m) => SizedBox(
                    width: 245,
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
                          Icon(m.icon, color: AppColors.forest),
                          const SizedBox(height: 10),
                          Text(m.value,
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.forest)),
                          Text(m.label, style: const TextStyle(color: AppColors.muted)),
                        ],
                      ),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildVendorRequests() {
    final items = _lists['vendor-requests']!;
    final pag = _pags['vendor-requests']!;
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: EmptyStateCard(
          icon: Icons.verified_user_outlined,
          title: 'No pending vendor applications',
          subtitle: 'All vendor onboarding requests have been reviewed.',
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ...items.map((v) {
          final id = (v['vendor_id'] ?? '').toString();
          return Container(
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
                Text('${v['name']} · ${v['category']}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Text('${v['phone']} · ${v['email'] ?? ''}',
                    style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    ElevatedButton(
                      onPressed: () => _runModeration(
                        () => _service.approveVendor(id),
                        'Vendor approved.',
                      ),
                      child: const Text('Approve'),
                    ),
                    OutlinedButton(
                      onPressed: () => _runModeration(
                        () => _service.rejectVendor(id),
                        'Vendor rejected.',
                      ),
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
                      child: const Text('Reject'),
                    ),
                    TextButton(
                      onPressed: () => _inspectDetail('vendor-requests', id, 'Vendor Request'),
                      child: const Text('Inspect'),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        PaginationBar(
          page: pag.page,
          totalPages: pag.pages,
          onPageChanged: (p) => _loadTab('vendor-requests', p),
        ),
      ],
    );
  }

  Widget _buildServices() {
    final items = _lists['services']!;
    final pag = _pags['services']!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ...items.map((s) {
          final id = (s['service_id'] ?? '').toString();
          final status = (s['status'] ?? 'pending').toString();
          return Container(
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
                      child: Text('${s['name']} (${s['category']})',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    ),
                    StatusBadge(status: status),
                  ],
                ),
                Text('Vendor: ${s['vendor_name']} · Price: ${s['price_range']}',
                    style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    if (status == 'pending')
                      ElevatedButton(
                        onPressed: () => _runModeration(
                            () => _service.approveService(id), 'Service published.'),
                        child: const Text('Approve'),
                      ),
                    if (status == 'published')
                      OutlinedButton(
                        onPressed: () => _runModeration(
                            () => _service.revertService(id), 'Service reverted to pending.'),
                        child: const Text('Revert to Pending'),
                      ),
                    TextButton(
                      onPressed: () => _runModeration(
                          () => _service.rejectService(id), 'Service rejected & removed.'),
                      style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                      child: const Text('Reject'),
                    ),
                    TextButton(
                      onPressed: () => _inspectDetail('services', id, 'Service Details'),
                      child: const Text('Inspect'),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        PaginationBar(
          page: pag.page,
          totalPages: pag.pages,
          onPageChanged: (p) => _loadTab('services', p),
        ),
      ],
    );
  }

  Widget _buildCards() {
    final items = _lists['cards']!;
    final pag = _pags['cards']!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ...items.map((c) {
          final id = (c['card_id'] ?? '').toString();
          final status = (c['status'] ?? 'pending').toString();
          return Container(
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
                      child: Text('${c['name']}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    ),
                    StatusBadge(status: status),
                  ],
                ),
                Text('Vendor: ${c['vendor_name']} · Price: ${c['price']} MAD',
                    style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    if (status == 'pending')
                      ElevatedButton(
                        onPressed: () => _runModeration(
                            () => _service.approveCard(id), 'Card template published.'),
                        child: const Text('Approve'),
                      ),
                    if (status == 'published')
                      OutlinedButton(
                        onPressed: () => _runModeration(
                            () => _service.revertCard(id), 'Card reverted to pending.'),
                        child: const Text('Revert'),
                      ),
                    TextButton(
                      onPressed: () => _runModeration(
                          () => _service.rejectCard(id), 'Card template rejected.'),
                      style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                      child: const Text('Reject'),
                    ),
                    TextButton(
                      onPressed: () => _inspectDetail('cards', id, 'Card Template'),
                      child: const Text('Inspect'),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        PaginationBar(
          page: pag.page,
          totalPages: pag.pages,
          onPageChanged: (p) => _loadTab('cards', p),
        ),
      ],
    );
  }

  Widget _buildBookings(LocaleProvider loc) {
    final items = _lists['bookings']!;
    final pag = _pags['bookings']!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ...items.map((b) {
          final id = (b['booking_id'] ?? '').toString();
          final status = (b['status'] ?? 'pending').toString();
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
                      Text('${b['name']}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(
                        '${b['user_name']} → ${b['vendor_name']} · ${loc.formatMoney((b['price'] as num?) ?? 0)}',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: status),
                if (status != 'canceled' && status != 'completed')
                  TextButton(
                    onPressed: () => _runModeration(
                        () => _service.cancelBooking(id), 'Booking canceled.'),
                    style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                    child: const Text('Cancel'),
                  ),
              ],
            ),
          );
        }),
        PaginationBar(
          page: pag.page,
          totalPages: pag.pages,
          onPageChanged: (p) => _loadTab('bookings', p),
        ),
      ],
    );
  }

  Widget _buildReviews() {
    final items = _lists['reviews']!;
    final pag = _pags['reviews']!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ...items.map((r) {
          final id = (r['review_id'] ?? '').toString();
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
                      Text('${r['name']} — ${r['rating']}/5 ★',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('By ${r['user_name']}: ${r['comment'] ?? ''}',
                          style: const TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove review',
                  onPressed: () =>
                      _runModeration(() => _service.deleteReview(id), 'Review removed.'),
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                ),
              ],
            ),
          );
        }),
        PaginationBar(
          page: pag.page,
          totalPages: pag.pages,
          onPageChanged: (p) => _loadTab('reviews', p),
        ),
      ],
    );
  }

  Widget _buildUsers() {
    final items = _lists['users']!;
    final pag = _pags['users']!;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ...items.map((u) {
          final id = (u['user_id'] ?? '').toString();
          final status = (u['status'] ?? 'Active').toString();
          final isBlocked = status == 'Blocked';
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
                      Text('${u['name']} (${u['role']})',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('${u['phone']}', style: const TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
                StatusBadge(status: status),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _runModeration(
                    () => _service.toggleUserBlock(id),
                    isBlocked ? 'User unblocked.' : 'User blocked.',
                  ),
                  child: Text(isBlocked ? 'Unblock' : 'Block'),
                ),
              ],
            ),
          );
        }),
        PaginationBar(
          page: pag.page,
          totalPages: pag.pages,
          onPageChanged: (p) => _loadTab('users', p),
        ),
      ],
    );
  }
}
