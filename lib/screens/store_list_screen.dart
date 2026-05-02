import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../models/retailer.dart';
import '../models/store.dart';
import '../services/location_service.dart';
import '../utils/distance.dart';
import '../widgets/disclaimer_banner.dart';
import '../widgets/store_card.dart';

class StoreListScreen extends StatefulWidget {
  const StoreListScreen({
    super.key,
    required this.dependencies,
    required this.retailer,
    required this.onChangeRetailer,
    required this.onStoreSelected,
  });

  final AppDependencies dependencies;
  final Retailer retailer;
  final VoidCallback onChangeRetailer;
  final ValueChanged<Store> onStoreSelected;

  @override
  State<StoreListScreen> createState() => _StoreListScreenState();
}

class _StoreListScreenState extends State<StoreListScreen> {
  final _searchController = TextEditingController();
  final _radiusOptions = const ['10', '25', '50', '100', 'all'];

  var _radius = '25';
  var _stores = <Store>[];
  var _loading = true;
  String? _error;
  UserLocation? _location;

  @override
  void initState() {
    super.initState();
    _loadStores();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant StoreListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.retailer.id != widget.retailer.id) {
      _loadStores();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStores({bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final stores = await widget.dependencies.stores.getStores(
        widget.retailer,
        forceRefresh: forceRefresh,
      );
      setState(() => _stores = stores);
    } catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _useLocation() async {
    try {
      final location = await widget.dependencies.location.currentLocation();
      setState(() => _location = location);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  double? get _radiusKm => _radius == 'all' ? null : double.parse(_radius);

  List<_StoreResult> get _visibleStores {
    final query = _searchController.text;
    final location = _location;
    final radiusKm = _radiusKm;

    final results = _stores.where((store) => store.matches(query)).map((store) {
      double? distance;
      if (location != null &&
          store.latitude != null &&
          store.longitude != null) {
        distance = haversineDistanceKm(
          location.latitude,
          location.longitude,
          store.latitude!,
          store.longitude!,
        );
      }
      return _StoreResult(store, distance);
    }).where((result) {
      if (radiusKm == null || result.distanceKm == null) return true;
      return result.distanceKm! <= radiusKm;
    }).toList();

    results.sort((a, b) {
      final aDistance = a.distanceKm ?? double.infinity;
      final bDistance = b.distanceKm ?? double.infinity;
      final distanceCompare = aDistance.compareTo(bDistance);
      if (distanceCompare != 0) return distanceCompare;
      return a.store.title.compareTo(b.store.title);
    });
    return results;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.retailer.name),
        actions: [
          TextButton(
            onPressed: widget.onChangeRetailer,
            child: const Text('Change'),
          ),
        ],
      ),
      body: Column(
        children: [
          const DisclaimerBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _useLocation,
                        icon: const Icon(Icons.my_location),
                        label: Text(
                          _location == null ? 'Use GPS' : 'Location set',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: _radius,
                      items: _radiusOptions
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(
                                value == 'all' ? 'Everywhere' : '$value km',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _radius = value!),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Search store, city, postal code',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildStoreBody()),
        ],
      ),
    );
  }

  Widget _buildStoreBody() {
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
                onPressed: () => _loadStores(forceRefresh: true),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final stores = _visibleStores;
    if (stores.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadStores(forceRefresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            Center(child: Text('No stores match your filters.')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadStores(forceRefresh: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: stores.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final result = stores[index];
          return StoreCard(
            store: result.store,
            distanceKm: result.distanceKm,
            onTap: () => widget.onStoreSelected(result.store),
          );
        },
      ),
    );
  }
}

class _StoreResult {
  const _StoreResult(this.store, this.distanceKm);

  final Store store;
  final double? distanceKm;
}
