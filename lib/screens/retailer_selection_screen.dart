import 'package:flutter/material.dart';

import '../constants.dart';
import '../models/retailer.dart';
import '../widgets/disclaimer_banner.dart';
import '../widgets/retailer_card.dart';

class RetailerSelectionScreen extends StatelessWidget {
  const RetailerSelectionScreen({
    super.key,
    required this.onSelected,
  });

  final ValueChanged<Retailer> onSelected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(appName)),
      body: Column(
        children: [
          const DisclaimerBanner(),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
              ),
              itemCount: Retailer.supported.length,
              itemBuilder: (context, index) {
                final retailer = Retailer.supported[index];
                return RetailerCard(
                  retailer: retailer,
                  onTap: () => onSelected(retailer),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
