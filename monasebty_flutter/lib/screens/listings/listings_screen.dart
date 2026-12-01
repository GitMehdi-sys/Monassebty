import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/laayoune_directory.dart';
import '../../models/listing_model.dart';
import '../../providers/app_config_provider.dart';
import '../../widgets/service_card.dart';
import '../../widgets/status_badge.dart';

class ListingsScreen extends StatefulWidget {
  final String initialCategory;
  final String initialQuery;
  final bool initialDiscountsOnly;
  final void Function(ListingItem item) onOpenItem;

  const ListingsScreen({
    super.key,
    this.initialCategory = 'all',
    this.initialQuery = '',
    this.initialDiscountsOnly = false,
    required this.onOpenItem,
  });

  @override
  State<ListingsScreen> createState() => _ListingsScreenState();
}

class _ListingsScreenState extends State<ListingsScreen> {
  late TextEditingController _queryCtrl;
  late TextEditingController _minBudgetCtrl;
  late TextEditingController _maxBudgetCtrl;

  String _category = 'all';
  String _selectedCity = '';
  String _selectedRefund = '';
  bool _discountsOnly = false;
  int _page = 1;

  bool _loading = true;
  String? _error;
  List<ListingItem> _items = [];
  PaginationMeta _pagination = const PaginationMeta();
  FilterOptions _filters = const FilterOptions();
  List<TrendingItem> _trending = [];

  static const _defaultCategories = [
    'all',
    'Wedding Venues',
    'Photographers',
    'Bridal Makeup',
    'Henna Artists',
    'Bridal Wear',
    'Car Rental',
    'Wedding Cards',
    'Catering',
  ];

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory.isEmpty ? 'all' : widget.initialCategory;
    _discountsOnly = widget.initialDiscountsOnly;
    _queryCtrl = TextEditingController(text: widget.initialQuery);
    _minBudgetCtrl = TextEditingController();
    _maxBudgetCtrl = TextEditingController();
    _loadFiltersAndTrending();
    _fetchListings();
  }

  @override
  void didUpdateWidget(covariant ListingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCategory != widget.initialCategory ||
        oldWidget.initialQuery != widget.initialQuery ||
        oldWidget.initialDiscountsOnly != widget.initialDiscountsOnly) {
      _category = widget.initialCategory.isEmpty ? 'all' : widget.initialCategory;
      _queryCtrl.text = widget.initialQuery;
      _discountsOnly = widget.initialDiscountsOnly;
      _page = 1;
      _fetchListings();
    }
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    _minBudgetCtrl.dispose();
    _maxBudgetCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadFiltersAndTrending() async {
    final config = context.read<AppConfigProvider>();
    try {
      final results = await Future.wait([
        config.publicService.getFilters(),
        config.publicService.getTrending(),
      ]);
      if (!mounted) return;
      setState(() {
        _filters = results[0] as FilterOptions;
        _trending = results[1] as List<TrendingItem>;
      });
    } catch (_) {
      // Non-blocking fallback
    }
  }

  Future<void> _fetchListings() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final config = context.read<AppConfigProvider>();
    final query = _queryCtrl.text.trim();
    final minB = num.tryParse(_minBudgetCtrl.text.trim());
    final maxB = num.tryParse(_maxBudgetCtrl.text.trim());

    try {
      ({List<ListingItem> data, PaginationMeta pagination}) res;
      if (_discountsOnly) {
        res = await config.publicService.getDiscountedServices(
          category: _category == 'all' ? null : _category,
          city: _selectedCity.isEmpty ? null : _selectedCity,
          budgetMin: minB,
          budgetMax: maxB,
          page: _page,
          limit: 12,
        );
      } else if (query.isNotEmpty) {
        res = await config.publicService.searchServices(
          query: query,
          city: _selectedCity.isEmpty ? null : _selectedCity,
          category: _category == 'all' ? null : _category,
          page: _page,
          limit: 12,
        );
      } else {
        res = await config.publicService.getServicesByCategory(
          _category,
          page: _page,
          limit: 12,
          city: _selectedCity.isEmpty ? null : _selectedCity,
          budgetMin: minB,
          budgetMax: maxB,
          refundPolicy: _selectedRefund.isEmpty ? null : _selectedRefund,
        );
      }

      if (!mounted) return;
      setState(() {
        _items = res.data;
        _pagination = res.pagination;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (config.allowBetaFallback) {
        final local = LaayouneDirectory.queryVendors(
          category: _category,
          query: query,
          page: _page,
          limit: 12,
        );
        setState(() {
          _items = _discountsOnly ? [] : local.data;
          _pagination = local.pagination;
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

  void _resetFilters() {
    _queryCtrl.clear();
    _minBudgetCtrl.clear();
    _maxBudgetCtrl.clear();
    setState(() {
      _category = 'all';
      _selectedCity = '';
      _selectedRefund = '';
      _discountsOnly = false;
      _page = 1;
    });
    _fetchListings();
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;
    final cols = width >= 1080 ? 3 : width >= 640 ? 2 : 1;

    final categories = <String>{
      ..._defaultCategories,
      ..._filters.categories,
    }.toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1240),
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16, vertical: 20),
          children: [
            Text(
              _discountsOnly
                  ? loc.t('Wedding Deals & Offers')
                  : loc.t('Explore Wedding Services'),
              style: AppTheme.displayStyle(loc.locale, fontSize: isWide ? 38 : 30),
            ),
            const SizedBox(height: 6),
            Text(
              '${_pagination.total} ${loc.t('results available')}',
              style: const TextStyle(color: AppColors.muted, fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _queryCtrl,
                          decoration: InputDecoration(
                            hintText: loc.t('Search by name, service, or keyword...'),
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _queryCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _queryCtrl.clear();
                                      _page = 1;
                                      _fetchListings();
                                    },
                                  )
                                : null,
                          ),
                          onSubmitted: (_) {
                            _page = 1;
                            _fetchListings();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {
                          _page = 1;
                          _fetchListings();
                        },
                        child: Text(loc.t('Search')),
                      ),
                    ],
                  ),
                  if (_trending.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${loc.t('Trending')}:',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                        ..._trending.map((tr) => ActionChip(
                              label: Text(tr.name, style: const TextStyle(fontSize: 12)),
                              onPressed: () {
                                _queryCtrl.text = tr.name;
                                _page = 1;
                                _fetchListings();
                              },
                            )),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: isWide ? 220 : double.infinity,
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('cat_$_category'),
                          initialValue: categories.contains(_category) ? _category : 'all',
                          decoration: InputDecoration(labelText: loc.t('Category')),
                          items: categories
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(loc.t(c == 'all' ? 'All local services' : c)),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              _category = val ?? 'all';
                              _page = 1;
                            });
                            _fetchListings();
                          },
                        ),
                      ),
                      SizedBox(
                        width: isWide ? 180 : double.infinity,
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('city_$_selectedCity'),
                          initialValue: _filters.cities.contains(_selectedCity) ? _selectedCity : '',
                          decoration: InputDecoration(labelText: loc.t('City')),
                          items: [
                            DropdownMenuItem(value: '', child: Text(loc.t('All cities'))),
                            ..._filters.cities.map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            ),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedCity = val ?? '';
                              _page = 1;
                            });
                            _fetchListings();
                          },
                        ),
                      ),
                      if (_filters.refundPolicies.isNotEmpty)
                        SizedBox(
                          width: isWide ? 200 : double.infinity,
                          child: DropdownButtonFormField<String>(
                            key: ValueKey('ref_$_selectedRefund'),
                            initialValue: _filters.refundPolicies.contains(_selectedRefund)
                                ? _selectedRefund
                                : '',
                            decoration: InputDecoration(labelText: loc.t('Refund policy')),
                            items: [
                              DropdownMenuItem(value: '', child: Text(loc.t('Any policy'))),
                              ..._filters.refundPolicies.map(
                                (p) => DropdownMenuItem(value: p, child: Text(p)),
                              ),
                            ],
                            onChanged: (val) {
                              setState(() {
                                _selectedRefund = val ?? '';
                                _page = 1;
                              });
                              _fetchListings();
                            },
                          ),
                        ),
                      SizedBox(
                        width: 120,
                        child: TextField(
                          controller: _minBudgetCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: loc.t('Min MAD')),
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        child: TextField(
                          controller: _maxBudgetCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: loc.t('Max MAD')),
                        ),
                      ),
                      FilterChip(
                        label: Text(loc.t('Deals only')),
                        selected: _discountsOnly,
                        onSelected: (v) {
                          setState(() {
                            _discountsOnly = v;
                            _page = 1;
                          });
                          _fetchListings();
                        },
                      ),
                      TextButton(
                        onPressed: _resetFilters,
                        child: Text(loc.t('Reset')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 64),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              EmptyStateCard(
                icon: Icons.error_outline,
                title: loc.t('Unable to load listings'),
                subtitle: _error!,
                actionLabel: loc.t('Retry'),
                onAction: _fetchListings,
              )
            else if (_items.isEmpty)
              EmptyStateCard(
                icon: Icons.search_off,
                title: loc.t('No matching wedding services'),
                subtitle: loc.t('Try adjusting your search keywords, budget range, or category filters.'),
                actionLabel: loc.t('Reset filters'),
                onAction: _resetFilters,
              )
            else ...[
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 325,
                ),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return ServiceCard(
                    item: item,
                    onTap: () => widget.onOpenItem(item),
                  );
                },
              ),
              PaginationBar(
                page: _pagination.page,
                totalPages: _pagination.pages,
                onPageChanged: (nextPage) {
                  setState(() => _page = nextPage);
                  _fetchListings();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
