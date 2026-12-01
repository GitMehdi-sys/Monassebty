import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/dashboard_models.dart';
import '../../models/listing_model.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/estimate_provider.dart';
import '../../services/user_dashboard_service.dart';
import '../../widgets/status_badge.dart';

class UserDashboardScreen extends StatefulWidget {
  final VoidCallback onExplore;
  final VoidCallback onOpenVendorPortal;

  const UserDashboardScreen({
    super.key,
    required this.onExplore,
    required this.onOpenVendorPortal,
  });

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  late UserDashboardService _service;

  bool _loading = true;
  String? _error;

  UserStats _stats = const UserStats();
  List<EstimationModel> _estimations = [];
  PaginationMeta _estPagination = const PaginationMeta();
  List<BookingModel> _bookings = [];
  PaginationMeta _bookPagination = const PaginationMeta();
  List<UserReviewEntry> _reviews = [];
  PaginationMeta _revPagination = const PaginationMeta();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _service = UserDashboardService(context.read<AppConfigProvider>().apiClient);
    _loadAll();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll({int estPage = 1, int bookPage = 1, int revPage = 1}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _service.getStats(),
        _service.getEstimations(page: estPage, limit: 5),
        _service.getBookings(page: bookPage, limit: 5),
        _service.getReviews(page: revPage, limit: 5),
      ]);
      if (!mounted) return;
      final estRes = results[1] as ({List<EstimationModel> data, PaginationMeta pagination});
      final bookRes = results[2] as ({List<BookingModel> data, PaginationMeta pagination});
      final revRes = results[3] as ({List<UserReviewEntry> data, PaginationMeta pagination});

      setState(() {
        _stats = results[0] as UserStats;
        _estimations = estRes.data;
        _estPagination = estRes.pagination;
        _bookings = bookRes.data;
        _bookPagination = bookRes.pagination;
        _reviews = revRes.data;
        _revPagination = revRes.pagination;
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

  Future<void> _convertEstimation(EstimationModel est) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 14)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked == null || !mounted) return;
    try {
      await _service.convertEstimationToBookings(
        estimationId: est.estimationId,
        dateTime: picked.toIso8601String(),
      );
      if (mounted) {
        context.read<EstimateProvider>().fetchEstimation();
        _snack('Estimation converted to bookings!');
        _loadAll();
      }
    } catch (e) {
      _snack(e.toString(), error: true);
    }
  }

  Future<void> _cancelBooking(String bookingId) async {
    try {
      await _service.cancelBooking(bookingId);
      _snack('Booking canceled.');
      _loadAll(bookPage: _bookPagination.page);
    } catch (e) {
      _snack(e.toString(), error: true);
    }
  }

  Future<void> _openReviewDialog(UserReviewEntry entry) async {
    int stars = 5;
    final commentCtrl = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Review ${entry.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (idx) {
                  final val = idx + 1;
                  return IconButton(
                    onPressed: () => setDialogState(() => stars = val),
                    icon: Icon(
                      val <= stars ? Icons.star : Icons.star_border,
                      color: AppColors.gold,
                      size: 30,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Share your experience',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Submit Review'),
            ),
          ],
        ),
      ),
    );
    if (submitted == true && mounted) {
      try {
        await _service.submitReview(
          bookingId: entry.bookingId,
          rating: stars,
          comment: commentCtrl.text.trim(),
        );
        _snack('Thank you for your review!');
        _loadAll(revPage: _revPagination.page);
      } catch (e) {
        _snack(e.toString(), error: true);
      }
    }
    commentCtrl.dispose();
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
    final user = auth.user;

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
                          'Welcome, ${user?.displayName ?? 'Couple'}',
                          style: AppTheme.displayStyle(loc.locale, fontSize: 30),
                        ),
                        Text(
                          user?.phone ?? '',
                          style: const TextStyle(color: AppColors.muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  if (user?.isVendor == true)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: OutlinedButton(
                        onPressed: widget.onOpenVendorPortal,
                        child: const Text('Vendor View'),
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await auth.logout();
                      if (context.mounted) {
                        context.read<EstimateProvider>().resetLocal();
                      }
                    },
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
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'Estimations'),
                Tab(text: 'Bookings'),
                Tab(text: 'Reviews'),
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
                            title: 'Could not load dashboard',
                            subtitle: _error!,
                            actionLabel: 'Retry',
                            onAction: () => _loadAll(),
                          ),
                        )
                      : TabBarView(
                          controller: _tabCtrl,
                          children: [
                            _buildOverview(loc),
                            _buildEstimations(loc),
                            _buildBookings(loc),
                            _buildReviews(),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverview(LocaleProvider loc) {
    final cards = [
      (label: 'Total Bookings', value: '${_stats.bookings}', icon: Icons.event_note),
      (label: 'Pending', value: '${_stats.pendingBookings}', icon: Icons.hourglass_bottom),
      (label: 'Confirmed', value: '${_stats.confirmedBookings}', icon: Icons.check_circle_outline),
      (label: 'Completed', value: '${_stats.completedBookings}', icon: Icons.verified_outlined),
      (label: 'Estimations', value: '${_stats.estimations}', icon: Icons.calculate_outlined),
      (
        label: 'Estimated Spend',
        value: loc.formatMoney(_stats.totalEstimationCost),
        icon: Icons.account_balance_wallet_outlined
      ),
    ];

    return RefreshIndicator(
      onRefresh: () => _loadAll(),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: cards
                .map((c) => SizedBox(
                      width: 240,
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
                            Icon(c.icon, color: AppColors.forest),
                            const SizedBox(height: 10),
                            Text(
                              c.value,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.forest,
                              ),
                            ),
                            Text(c.label, style: const TextStyle(color: AppColors.muted)),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: widget.onExplore,
            icon: const Icon(Icons.explore_outlined, size: 18),
            label: const Text('Browse Wedding Vendors & Cards'),
          ),
        ],
      ),
    );
  }

  Widget _buildEstimations(LocaleProvider loc) {
    if (_estimations.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: EmptyStateCard(
          icon: Icons.calculate_outlined,
          title: 'No estimations yet',
          subtitle: 'Add services or invitation cards to estimate your wedding budget.',
          actionLabel: 'Browse Services',
          onAction: widget.onExplore,
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ..._estimations.map((est) => Container(
              margin: const EdgeInsets.only(bottom: 14),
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
                      Text(
                        'Total: ${loc.formatMoney(est.totalCost)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.forest,
                        ),
                      ),
                      StatusBadge(status: est.status),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...est.services.map((s) => Text(
                        '• ${s.name} (${s.packageName}) × ${s.quantity} — ${loc.formatMoney(s.subtotal)}',
                        style: const TextStyle(fontSize: 13.5),
                      )),
                  ...est.cards.map((c) => Text(
                        '• ${c.name} × ${c.quantity} — ${loc.formatMoney(c.subtotal)}',
                        style: const TextStyle(fontSize: 13.5),
                      )),
                  if (est.status == 'active') ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      children: [
                        ElevatedButton(
                          onPressed: () => _convertEstimation(est),
                          child: const Text('Convert to Bookings'),
                        ),
                        OutlinedButton(
                          onPressed: () async {
                            await _service.removeEstimation(est.estimationId);
                            _loadAll(estPage: _estPagination.page);
                          },
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            )),
        PaginationBar(
          page: _estPagination.page,
          totalPages: _estPagination.pages,
          onPageChanged: (p) => _loadAll(estPage: p),
        ),
      ],
    );
  }

  Widget _buildBookings(LocaleProvider loc) {
    if (_bookings.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: EmptyStateCard(
          icon: Icons.event_busy_outlined,
          title: 'No bookings yet',
          subtitle: 'Request a booking from any service or card listing.',
          actionLabel: 'Explore Vendors',
          onAction: widget.onExplore,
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
                        child: Text(
                          b.name,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ),
                      StatusBadge(status: b.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Date: ${b.date.split('T').first} · Price: ${loc.formatMoney(b.price)}',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: [
                      if (b.vendorPhone.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () {
                            final digits = b.vendorPhone.replaceAll(RegExp(r'[^0-9]'), '');
                            launchUrl(
                              Uri.parse('https://wa.me/$digits'),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                          icon: const Icon(Icons.chat_outlined, size: 17),
                          label: const Text('WhatsApp Vendor'),
                        ),
                      if (b.status == 'pending')
                        TextButton(
                          onPressed: () => _cancelBooking(b.bookingId),
                          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                          child: const Text('Cancel Booking'),
                        ),
                    ],
                  ),
                ],
              ),
            )),
        PaginationBar(
          page: _bookPagination.page,
          totalPages: _bookPagination.pages,
          onPageChanged: (p) => _loadAll(bookPage: p),
        ),
      ],
    );
  }

  Widget _buildReviews() {
    if (_reviews.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: EmptyStateCard(
          icon: Icons.star_border,
          title: 'No completed bookings to review yet',
          subtitle: 'Once a vendor marks your booking completed, you can leave a verified review here.',
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ..._reviews.map((entry) => Container(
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
                        Text(
                          entry.name,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        if (entry.hasReview)
                          Text(
                            'Rated ${entry.review!['rating']}/5: ${entry.review!['comment'] ?? ''}',
                            style: const TextStyle(color: AppColors.muted),
                          )
                        else
                          const Text(
                            'Completed booking ready for your review',
                            style: TextStyle(color: AppColors.muted),
                          ),
                      ],
                    ),
                  ),
                  if (!entry.hasReview)
                    ElevatedButton(
                      onPressed: () => _openReviewDialog(entry),
                      child: const Text('Write Review'),
                    ),
                ],
              ),
            )),
        PaginationBar(
          page: _revPagination.page,
          totalPages: _revPagination.pages,
          onPageChanged: (p) => _loadAll(revPage: p),
        ),
      ],
    );
  }
}
