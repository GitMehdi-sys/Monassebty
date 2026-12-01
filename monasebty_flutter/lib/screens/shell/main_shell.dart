import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/listing_model.dart';
import '../../providers/app_config_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/estimate_provider.dart';
import '../../providers/shortlist_provider.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/estimate_sheet.dart';
import '../../widgets/language_switch.dart';
import '../../widgets/server_settings_dialog.dart';
import '../auth/admin_auth_screen.dart';
import '../auth/user_auth_screen.dart';
import '../auth/vendor_auth_screen.dart';
import '../dashboard/admin_dashboard_screen.dart';
import '../dashboard/user_dashboard_screen.dart';
import '../dashboard/vendor_dashboard_screen.dart';
import '../details/card_details_screen.dart';
import '../details/service_details_screen.dart';
import '../home/home_screen.dart';
import '../info/info_screens.dart';
import '../listings/listings_screen.dart';
import '../shortlist/shortlist_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _tabIndex = 0;
  String _exploreCategory = 'all';
  String _exploreQuery = '';
  bool _exploreDiscountsOnly = false;
  bool _vendorPrefersUserDash = false;

  void _navigateExplore({
    String? category,
    String? query,
    bool discountsOnly = false,
  }) {
    setState(() {
      _exploreCategory = category ?? 'all';
      _exploreQuery = query ?? '';
      _exploreDiscountsOnly = discountsOnly;
      _tabIndex = 1;
    });
  }

  void _openItem(ListingItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => item.isCard
            ? CardDetailsScreen(
                listing: item,
                onRequireSignIn: () {
                  Navigator.of(context).pop();
                  setState(() => _tabIndex = 4);
                },
              )
            : ServiceDetailsScreen(
                listing: item,
                onRequireSignIn: () {
                  Navigator.of(context).pop();
                  setState(() => _tabIndex = 4);
                },
              ),
      ),
    );
  }

  void _openVendorPortal() {
    final user = context.read<AuthProvider>().user;
    if (user != null && user.isVendor) {
      setState(() {
        _vendorPrefersUserDash = false;
        _tabIndex = 4;
      });
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VendorAuthScreen(
          onSuccess: () {
            Navigator.of(context).pop();
            setState(() {
              _vendorPrefersUserDash = false;
              _tabIndex = 4;
            });
          },
        ),
      ),
    );
  }

  void _openAdminPortal() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminAuthScreen(
          onSuccess: () {
            Navigator.of(context).pop();
            setState(() => _tabIndex = 4);
          },
        ),
      ),
    );
  }

  void _openEstimateSheet() {
    EstimateSheet.show(
      context,
      onRequireSignIn: () => setState(() => _tabIndex = 4),
      onConvertedToBookings: () => setState(() => _tabIndex = 4),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final config = context.watch<AppConfigProvider>();
    final auth = context.watch<AuthProvider>();
    final shortlist = context.watch<ShortlistProvider>();
    final estimate = context.watch<EstimateProvider>();
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 820;

    final pages = [
      HomeScreen(
        onNavigateExplore: _navigateExplore,
        onOpenItem: _openItem,
        onOpenVendorPortal: _openVendorPortal,
        onOpenChatbot: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ChatbotScreen()),
        ),
      ),
      ListingsScreen(
        initialCategory: _exploreCategory,
        initialQuery: _exploreQuery,
        initialDiscountsOnly: _exploreDiscountsOnly,
        onOpenItem: _openItem,
      ),
      ShortlistScreen(
        onOpenItem: _openItem,
        onExplore: () => setState(() => _tabIndex = 1),
      ),
      HelpScreen(
        onOpenContact: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ContactScreen()),
        ),
        onOpenChatbot: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ChatbotScreen()),
        ),
        onExplore: () => setState(() => _tabIndex = 1),
      ),
      _buildAccountPage(auth),
    ];

    final navLabels = [
      loc.t('Home'),
      loc.t('Explore'),
      loc.t('Saved'),
      loc.t('Help'),
      loc.t('Account'),
    ];

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(isDesktop ? 72 : 62),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 12),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => setState(() => _tabIndex = 0),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                          child: BrandMark(markSize: isDesktop ? 32 : 28),
                        ),
                      ),
                      if (isDesktop) ...[
                        const SizedBox(width: 24),
                        ...List.generate(navLabels.length, (i) {
                          final active = _tabIndex == i;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: TextButton(
                              onPressed: () => setState(() => _tabIndex = i),
                              style: TextButton.styleFrom(
                                foregroundColor: active ? AppColors.forest : AppColors.muted,
                                backgroundColor: active ? AppColors.surface : Colors.transparent,
                              ),
                              child: Text(
                                i == 2 && shortlist.count > 0
                                    ? '${navLabels[i]} (${shortlist.count})'
                                    : navLabels[i],
                              ),
                            ),
                          );
                        }),
                      ],
                      const Spacer(),
                      Tooltip(
                        message: config.isConnected
                            ? 'Backend connected (${config.baseUrl})'
                            : 'Backend offline — tap to configure',
                        child: InkWell(
                          onTap: () => ServerSettingsDialog.show(context),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: config.isConnected
                                  ? AppColors.success.withValues(alpha: 0.1)
                                  : AppColors.gold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  config.isConnected ? Icons.cloud_done : Icons.cloud_off,
                                  size: 15,
                                  color:
                                      config.isConnected ? AppColors.success : AppColors.goldDark,
                                ),
                                if (isDesktop) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    config.isConnected ? 'API Live' : 'Beta / Offline',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: config.isConnected
                                          ? AppColors.success
                                          : AppColors.goldDark,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: loc.t('Wedding Estimate'),
                        onPressed: _openEstimateSheet,
                        icon: Badge(
                          isLabelVisible: estimate.itemCount > 0,
                          label: Text('${estimate.itemCount}'),
                          child: const Icon(Icons.calculate_outlined),
                        ),
                      ),
                      const SizedBox(width: 4),
                      LanguageSwitch(compact: !isDesktop),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      bottomNavigationBar: isDesktop
          ? null
          : NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
              backgroundColor: Colors.white,
              indicatorColor: AppColors.surfaceAlt,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: navLabels[0],
                ),
                NavigationDestination(
                  icon: const Icon(Icons.explore_outlined),
                  selectedIcon: const Icon(Icons.explore),
                  label: navLabels[1],
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: shortlist.count > 0,
                    label: Text('${shortlist.count}'),
                    child: const Icon(Icons.favorite_border),
                  ),
                  selectedIcon: const Icon(Icons.favorite),
                  label: navLabels[2],
                ),
                NavigationDestination(
                  icon: const Icon(Icons.help_outline),
                  selectedIcon: const Icon(Icons.help),
                  label: navLabels[3],
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline),
                  selectedIcon: const Icon(Icons.person),
                  label: navLabels[4],
                ),
              ],
            ),
    );
  }

  Widget _buildAccountPage(AuthProvider auth) {
    if (auth.isInitializing) {
      return const Center(child: CircularProgressIndicator());
    }
    final user = auth.user;
    if (user == null) {
      return UserAuthScreen(
        onSuccess: () => setState(() {}),
        onOpenVendorPortal: _openVendorPortal,
        onOpenAdminPortal: _openAdminPortal,
      );
    }
    if (user.isAdmin) {
      return const AdminDashboardScreen();
    }
    if (user.isVendor && !_vendorPrefersUserDash) {
      return const VendorDashboardScreen();
    }
    return UserDashboardScreen(
      onExplore: () => setState(() => _tabIndex = 1),
      onOpenVendorPortal: () => setState(() => _vendorPrefersUserDash = false),
    );
  }
}
