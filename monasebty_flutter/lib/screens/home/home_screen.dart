import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/laayoune_directory.dart';
import '../../models/listing_model.dart';
import '../../providers/app_config_provider.dart';
import '../../widgets/service_card.dart';
import '../../widgets/status_badge.dart';

class HomeScreen extends StatefulWidget {
  final void Function({String? category, String? query, bool discountsOnly}) onNavigateExplore;
  final void Function(ListingItem item) onOpenItem;
  final VoidCallback onOpenVendorPortal;
  final VoidCallback onOpenChatbot;

  const HomeScreen({
    super.key,
    required this.onNavigateExplore,
    required this.onOpenItem,
    required this.onOpenVendorPortal,
    required this.onOpenChatbot,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _carouselTimer;
  int _offerIndex = 0;
  bool _carouselPlaying = true;

  bool _loading = true;
  String? _error;
  List<ListingItem> _featured = [];
  List<ListingItem> _spotlight = [];
  String _selectedTabCategory = '';

  static const _categories = [
    (name: 'Wedding Venues', subtitle: 'Spaces for your day', icon: Icons.villa_outlined),
    (name: 'Photographers', subtitle: 'Keep your moments', icon: Icons.photo_camera_outlined),
    (name: 'Bridal Makeup', subtitle: 'Radiant bridal styling', icon: Icons.face_retouching_natural),
    (name: 'Henna Artists', subtitle: 'Traditional & modern art', icon: Icons.spa_outlined),
    (name: 'Bridal Wear', subtitle: 'Caftans & gowns', icon: Icons.checkroom_outlined),
    (name: 'Car Rental', subtitle: 'Arrive in style', icon: Icons.directions_car_outlined),
    (name: 'Wedding Cards', subtitle: 'Custom invitations', icon: Icons.mail_outline),
    (name: 'Catering', subtitle: 'Bring everyone together', icon: Icons.restaurant_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
    _startTimer();
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _startTimer() {
    _carouselTimer?.cancel();
    _carouselTimer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (_carouselPlaying && _spotlight.isNotEmpty && mounted) {
        setState(() {
          _offerIndex = (_offerIndex + 1) % _spotlight.length;
        });
      }
    });
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final config = context.read<AppConfigProvider>();
    try {
      final res = await config.publicService.getServicesByCategory('all', limit: 24);
      final recs = await config.publicService.getRecommendations(limit: 6).catchError((_) => <ListingItem>[]);
      if (!mounted) return;
      setState(() {
        _featured = res.data;
        _spotlight = recs.isNotEmpty ? recs : res.data.take(6).toList();
        if (_spotlight.isEmpty && config.allowBetaFallback) {
          _featured = LaayouneDirectory.vendors;
          _spotlight = LaayouneDirectory.vendors;
        }
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (config.allowBetaFallback) {
        setState(() {
          _featured = LaayouneDirectory.vendors;
          _spotlight = LaayouneDirectory.vendors;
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

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    final visibleFeatured = (_selectedTabCategory.isEmpty
            ? _featured
            : _featured.where((i) => i.category == _selectedTabCategory).toList())
        .take(6)
        .toList();

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildHero(context, loc, isWide),
          if (_spotlight.isNotEmpty) _buildSpotlightRibbon(loc, isWide),
          _buildCategoriesSection(loc, width),
          _buildFeaturedSection(loc, width, visibleFeatured),
          _buildVendorCallout(loc, isWide),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context, LocaleProvider loc, bool isWide) {
    return SizedBox(
      height: isWide ? 470 : 410,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/garden-wedding.jpg',
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.forestDark.withValues(alpha: 0.48),
                  AppColors.forestDark.withValues(alpha: 0.78),
                ],
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 20, vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white30),
                      ),
                      child: Text(
                        loc.t('LAAYOUNE · BETA'),
                        style: const TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${loc.t('Your wedding.')}\n${loc.t('Closer to home.')}',
                      style: AppTheme.displayStyle(
                        loc.locale,
                        fontSize: isWide ? 54 : 38,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Text(
                        loc.t('Find the people who will make your day. Local wedding venues, catering and photography.'),
                        style: AppTheme.bodyStyle(
                          loc.locale,
                          fontSize: isWide ? 16 : 14,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      constraints: const BoxConstraints(maxWidth: 680),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.forestDark.withValues(alpha: 0.25),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 10),
                          const Icon(Icons.search, color: AppColors.muted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                                hintText: loc.t('Search venues, photographers, cards...'),
                              ),
                              onSubmitted: (value) {
                                widget.onNavigateExplore(query: value.trim());
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              widget.onNavigateExplore(query: _searchCtrl.text.trim());
                            },
                            child: Text(loc.t('Search')),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpotlightRibbon(LocaleProvider loc, bool isWide) {
    final safeIdx = _offerIndex % _spotlight.length;
    final current = _spotlight[safeIdx];

    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 16, vertical: 18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        loc.t('Local spotlight'),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.goldDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${current.title} · ${loc.t(current.category)} · ${current.city}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => widget.onOpenItem(current),
                      child: Text(loc.t('Show business')),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: loc.t('Previous offer banner'),
                          onPressed: () {
                            setState(() {
                              _carouselPlaying = false;
                              _offerIndex = (safeIdx - 1 + _spotlight.length) % _spotlight.length;
                            });
                          },
                          icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                        ),
                        IconButton(
                          tooltip: _carouselPlaying
                              ? loc.t('Pause offer banners')
                              : loc.t('Play offer banners'),
                          onPressed: () => setState(() => _carouselPlaying = !_carouselPlaying),
                          icon: Icon(_carouselPlaying ? Icons.pause : Icons.play_arrow, size: 18),
                        ),
                        IconButton(
                          tooltip: loc.t('Next offer banner'),
                          onPressed: () {
                            setState(() {
                              _carouselPlaying = false;
                              _offerIndex = (safeIdx + 1) % _spotlight.length;
                            });
                          },
                          icon: const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                      ],
                    ),
                    Row(
                      children: List.generate(_spotlight.length, (idx) {
                        final active = idx == safeIdx;
                        return GestureDetector(
                          onTap: () => setState(() {
                            _carouselPlaying = false;
                            _offerIndex = idx;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 22 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active ? AppColors.forest : AppColors.border,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesSection(LocaleProvider loc, double width) {
    final isWide = width >= 900;
    final cols = width >= 1080 ? 4 : width >= 640 ? 2 : 1;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 16, vertical: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.t('The people behind your day').toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.8,
                            fontWeight: FontWeight.w800,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          loc.t('Every detail, in good hands.'),
                          style: AppTheme.displayStyle(loc.locale, fontSize: isWide ? 36 : 28),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => widget.onNavigateExplore(),
                    icon: const Icon(Icons.arrow_outward, size: 18),
                    label: Text(loc.t('Explore all vendors')),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _categories.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  mainAxisExtent: 94,
                ),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  return InkWell(
                    onTap: () => widget.onNavigateExplore(category: cat.name),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Icon(cat.icon, color: AppColors.forest),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loc.t(cat.name),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  loc.t(cat.subtitle),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward, size: 16, color: AppColors.muted),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedSection(
    LocaleProvider loc,
    double width,
    List<ListingItem> visibleFeatured,
  ) {
    final isWide = width >= 900;
    final cols = width >= 1040 ? 3 : width >= 640 ? 2 : 1;
    final filterTabs = ['', 'Wedding Venues', 'Photographers', 'Bridal Makeup', 'Wedding Cards', 'Catering'];

    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 16, vertical: 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.t('Find your perfect fit').toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.8,
                            fontWeight: FontWeight.w800,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          loc.t('Some lovely places to start.'),
                          style: AppTheme.displayStyle(loc.locale, fontSize: isWide ? 36 : 28),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => widget.onNavigateExplore(discountsOnly: true),
                    icon: const Icon(Icons.local_offer_outlined, size: 17),
                    label: Text(loc.t('Wedding Deals')),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: filterTabs.map((cat) {
                    final active = _selectedTabCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(loc.t(cat.isEmpty ? 'All local vendors' : cat)),
                        selected: active,
                        onSelected: (_) => setState(() => _selectedTabCategory = cat),
                        labelStyle: TextStyle(
                          color: active ? Colors.white : AppColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                EmptyStateCard(
                  icon: Icons.cloud_off,
                  title: 'Could not load listings',
                  subtitle: _error!,
                  actionLabel: 'Retry',
                  onAction: _loadData,
                )
              else if (visibleFeatured.isEmpty)
                EmptyStateCard(
                  icon: Icons.search_off,
                  title: loc.t('No listings in this category yet'),
                  subtitle: loc.t('Try viewing all categories or search across the full directory.'),
                  actionLabel: loc.t('Show all'),
                  onAction: () => setState(() => _selectedTabCategory = ''),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: visibleFeatured.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 325,
                  ),
                  itemBuilder: (context, index) {
                    final item = visibleFeatured[index];
                    return ServiceCard(
                      item: item,
                      onTap: () => widget.onOpenItem(item),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVendorCallout(LocaleProvider loc, bool isWide) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 16, vertical: 28),
          child: Container(
            padding: EdgeInsets.all(isWide ? 32 : 22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Flex(
              direction: isWide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment:
                  isWide ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  flex: isWide ? 2 : 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.t('FOR WEDDING PROFESSIONALS'),
                        style: const TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w800,
                          color: AppColors.goldDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        loc.t('Share your wedding services with local couples'),
                        style: AppTheme.displayStyle(loc.locale, fontSize: 28),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        loc.t('Manage service listings, wedding card templates, pricing packages, and incoming booking requests from your vendor portal.'),
                        style: const TextStyle(color: AppColors.muted, height: 1.45),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: isWide ? 24 : 0, height: isWide ? 0 : 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      onPressed: widget.onOpenVendorPortal,
                      icon: const Icon(Icons.storefront_outlined, size: 18),
                      label: Text(loc.t('Vendor Portal')),
                    ),
                    OutlinedButton.icon(
                      onPressed: widget.onOpenChatbot,
                      icon: const Icon(Icons.chat_bubble_outline, size: 18),
                      label: Text(loc.t('Wedding Assistant')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
