import 'package:flutter/material.dart';
import '../../../../core/l10n.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(t('Shop', 'Shop')),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            t('Shop folgt bald.', 'Shop coming soon.'),
            style: TextStyle(color: Colors.white54),
          ),
        ),
      ),
    );
  }
}