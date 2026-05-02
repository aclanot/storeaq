import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../models/retailer.dart';
import '../models/store.dart';
import 'deals_screen.dart';
import 'retailer_selection_screen.dart';
import 'store_list_screen.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({
    super.key,
    required this.dependencies,
  });

  final AppDependencies dependencies;

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  Retailer? _retailer;
  Store? _store;

  @override
  void initState() {
    super.initState();
    final retailerId = widget.dependencies.settings.getLastRetailerId();
    if (retailerId != null) {
      _retailer = Retailer.byId(retailerId);
    }
  }

  Future<void> _selectRetailer(Retailer retailer) async {
    await widget.dependencies.settings.setLastRetailerId(retailer.id);
    setState(() {
      _retailer = retailer;
      _store = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final retailer = _retailer;
    final store = _store;

    if (store != null && retailer != null) {
      return DealsScreen(
        dependencies: widget.dependencies,
        retailer: retailer,
        store: store,
        onBack: () => setState(() => _store = null),
      );
    }

    if (retailer == null) {
      return RetailerSelectionScreen(onSelected: _selectRetailer);
    }

    return StoreListScreen(
      dependencies: widget.dependencies,
      retailer: retailer,
      onChangeRetailer: () => setState(() => _retailer = null),
      onStoreSelected: (store) => setState(() => _store = store),
    );
  }
}
