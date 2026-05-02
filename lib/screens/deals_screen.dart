import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_dependencies.dart';
import '../models/deal.dart';
import '../models/retailer.dart';
import '../models/store.dart';
import '../utils/deal_sort.dart';
import '../widgets/deal_card.dart';
import '../widgets/disclaimer_banner.dart';

class DealsScreen extends StatefulWidget {
  const DealsScreen({
    super.key,
    required this.dependencies,
    required this.retailer,
    required this.store,
    required this.onBack,
  });

  final AppDependencies dependencies;
  final Retailer retailer;
  final Store store;
  final VoidCallback onBack;

  @override
  State<DealsScreen> createState() => _DealsScreenState();
}

class _DealsScreenState extends State<DealsScreen> {
  final _searchController = TextEditingController();

  var _deals = <Deal>[];
  var _favoriteKeys = <String>{};
  var _loading = true;
  var _sort = DealSort.discountPercentDesc;
  var _category = 'All';
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
    _loadDeals();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDeals({bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await widget.dependencies.deals.getDeals(
        retailer: widget.retailer,
        storeNumber: widget.store.storeNumber,
        forceRefresh: forceRefresh,
      );
      final keys = await widget.dependencies.favorites.keys();
      setState(() {
        _deals = results;
        _favoriteKeys = keys;
      });
    } catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<String> get _categories {
    final categories = _deals
        .map((deal) => deal.category)
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return ['All', ...categories];
  }

  List<Deal> get _visibleDeals {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _deals.where((deal) {
      final matchesSearch =
          query.isEmpty || deal.title.toLowerCase().contains(query);
      final matchesCategory = _category == 'All' || deal.category == _category;
      return matchesSearch && matchesCategory;
    });
    return sortDeals(filtered, _sort);
  }

  Future<void> _toggleFavorite(Deal deal) async {
    await widget.dependencies.favorites.toggle(
      retailer: widget.retailer,
      storeNumber: widget.store.storeNumber,
      deal: deal,
    );
    final keys = await widget.dependencies.favorites.keys();
    setState(() => _favoriteKeys = keys);
  }

  Future<void> _openDeal(Deal deal) async {
    final url = deal.productUrl(widget.retailer);
    if (url == null) return;
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open product page.')),
      );
    }
  }

  bool _isFavorite(Deal deal) {
    return _favoriteKeys.contains('${widget.retailer.id}:${deal.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
        ),
        title: Text(widget.store.title),
      ),
      body: Column(
        children: [
          const DisclaimerBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Search products',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue:
                            _categories.contains(_category) ? _category : 'All',
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: _categories
                            .map(
                              (category) => DropdownMenuItem(
                                value: category,
                                child: Text(
                                  category,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _category = value);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<DealSort>(
                        initialValue: _sort,
                        decoration: const InputDecoration(
                          labelText: 'Sort',
                          border: OutlineInputBorder(),
                        ),
                        items: DealSort.values
                            .map(
                              (sort) => DropdownMenuItem(
                                value: sort,
                                child: Text(
                                  sort.label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _sort = value);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(child: _buildDealBody()),
        ],
      ),
    );
  }

  Widget _buildDealBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => _loadDeals(forceRefresh: true),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final deals = _visibleDeals;
    if (deals.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadDeals(forceRefresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Center(child: Text('No deals found.')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadDeals(forceRefresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: deals.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final deal = deals[index];
          return DealCard(
            deal: deal,
            retailer: widget.retailer,
            isFavorite: _isFavorite(deal),
            onFavorite: () => _toggleFavorite(deal),
            onOpen: () => _openDeal(deal),
          );
        },
      ),
    );
  }
}
