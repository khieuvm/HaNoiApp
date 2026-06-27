import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../core/locale/app_localizations.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../data/offer_model.dart';

class OfferDetailPage extends StatelessWidget {
  final OfferModel offer;
  const OfferDetailPage({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(offer.merchant ?? 'Khuyến mãi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Discount badge
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    Colors.deepOrange,
                    Colors.orange.shade400,
                  ]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  offer.discount ?? 'SALE',
                  style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Text(offer.displayTitle,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            // Merchant
            if (offer.merchant != null)
              Row(
                children: [
                  Icon(Icons.store, size: 18, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(offer.merchant!,
                      style: TextStyle(
                          fontSize: 15, color: Colors.grey[700])),
                ],
              ),
            const SizedBox(height: 12),

            // Validity period
            if (offer.validFrom != null || offer.validTo != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.schedule, color: Colors.deepOrange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (offer.validFrom != null)
                            Text(
                                '${localeProvider.isVi ? "Từ" : "From"}: ${DateFormat('dd/MM/yyyy').format(offer.validFrom!)}'),
                          if (offer.validTo != null)
                            Text(
                                '${localeProvider.isVi ? "Đến" : "To"}: ${DateFormat('dd/MM/yyyy').format(offer.validTo!)}'),
                        ],
                      ),
                    ),
                    if (offer.daysLeft != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: offer.daysLeft! <= 7
                              ? Colors.red
                              : Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          S.daysLeft(offer.daysLeft!),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            // Promo code
            if (offer.promoCode != null) ...[
              Text(S.promoCode,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  Clipboard.setData(
                      ClipboardData(text: offer.promoCode!));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(S.copied)),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: Colors.deepOrange,
                        style: BorderStyle.solid,
                        width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(offer.promoCode!,
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3,
                              color: Colors.deepOrange)),
                      const SizedBox(width: 8),
                      Icon(Icons.copy,
                          size: 18, color: Colors.grey[500]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Description
            if (offer.description != null) ...[
              Text(localeProvider.isVi ? 'Chi tiết' : 'Details',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(offer.displayDescription,
                  style:
                      theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
            ],

            // Category
            if (offer.categoryName.isNotEmpty) ...[
              const SizedBox(height: 16),
              Chip(
                avatar: const Icon(Icons.category, size: 16),
                label: Text(offer.categoryName),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
