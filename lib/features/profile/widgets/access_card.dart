import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AccessCard extends StatelessWidget {
  final List<String> exchanges;
  final List<String> products;
  final List<String> orderTypes;

  const AccessCard({
    super.key,
    required this.exchanges,
    required this.products,
    required this.orderTypes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.bg1,
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _Section(label: 'Exchanges',   items: exchanges),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),
          _Section(label: 'Products',    items: products),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),
          _Section(label: 'Order Types', items: orderTypes),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String       label;
  final List<String> items;
  const _Section({required this.label, required this.items});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      Wrap(
        spacing:    8,
        runSpacing: 6,
        children:   items.map((i) => _Chip(label: i)).toList(),
      ),
    ],
  );
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color:        AppColors.accentDim,
      borderRadius: BorderRadius.circular(8),
      border:       Border.all(color: AppColors.borderAccent),
    ),
    child: Text(
      label,
      style: const TextStyle(
                fontSize:   11,
        fontWeight: FontWeight.w500,
        color:      AppColors.accent,
      ),
    ),
  );
}
