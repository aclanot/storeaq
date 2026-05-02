import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_dependencies.dart';
import '../models/saved_deal.dart';
import '../widgets/deal_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({
    super.key,
    required this.dependencies,
  });

  final AppDependencies dependencies;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  var _favorites = <SavedDeal>[];
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final favorites = await widget.dependencies.favorites.list();
    if (!mounted) return;
    setState(() {
      _favorites = favorites;
      _loading = false;
    });
  }

  Future<void> _remove(SavedDeal favorite) async {
    await widget.dependencies.favorites.remove(
      retailer: favorite.retailer,
      deal: favorite.deal,
    );
    await _load();
  }

  Future<void> _open(SavedDeal favorite) async {
    final url = favorite.deal.productUrl(favorite.retailer);
    if (url == null) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_favorites.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 140),
            Center(child: Text('No favorites saved yet.')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _favorites.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final favorite = _favorites[index];
          return DealCard(
            deal: favorite.deal,
            retailer: favorite.retailer,
            isFavorite: true,
            storeLabel: favorite.storeNumber.isEmpty
                ? favorite.retailer.name
                : '${favorite.retailer.name} store ${favorite.storeNumber}',
            onFavorite: () => _remove(favorite),
            onOpen: () => _open(favorite),
          );
        },
      ),
    );
  }
}
