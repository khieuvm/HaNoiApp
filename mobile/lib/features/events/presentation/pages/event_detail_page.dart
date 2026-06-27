import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../data/event_model.dart';
import '../../../../shared/widgets/app_cached_image.dart';

class EventDetailPage extends StatelessWidget {
  final EventModel event;
  const EventDetailPage({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFmt = localeProvider.isVi ? 'EEEE, dd/MM/yyyy • HH:mm' : 'EEEE, dd MMMM yyyy • HH:mm';
    final localeName = localeProvider.isVi ? 'vi' : 'en';
    final dateFormat = DateFormat(dateFmt, localeName);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(event.displayTitle,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              background: event.imageUrl != null
                  ? AppCachedImage(imageUrl: event.imageUrl, fit: BoxFit.cover)
                  : _placeholder(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category + Price row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(event.categoryName,
                            style: TextStyle(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontSize: 12)),
                      ),
                      const Spacer(),
                      Text(event.price,
                          style: TextStyle(
                              color: event.price == 'Free'
                                  ? Colors.green
                                  : theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Date
                  _infoRow(
                    Icons.calendar_today,
                    dateFormat.format(event.startDate),
                    subtitle: event.endDate != null
                        ? '${localeProvider.isVi ? "Đến" : "Until"} ${dateFormat.format(event.endDate!)}'
                        : null,
                  ),
                  const SizedBox(height: 12),

                  // Location
                  if (event.displayLocation.isNotEmpty || event.displayAddress.isNotEmpty)
                    _infoRow(
                      Icons.location_on,
                      event.displayLocation,
                      subtitle: event.displayAddress.isNotEmpty ? event.displayAddress : null,
                    ),
                  const SizedBox(height: 16),

                  // Description
                  if (event.description != null) ...[
                    Text(localeProvider.isVi ? 'Mô tả' : 'Description',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(event.displayDescription,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(height: 1.5)),
                  ],

                  const SizedBox(height: 16),

                  // Source
                  if (event.source != null)
                    Text('${localeProvider.isVi ? "Nguồn" : "Source"}: ${event.source}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: Colors.grey[300],
      child: const Center(
          child: Icon(Icons.event, size: 60, color: Colors.grey)),
    );
  }

  Widget _infoRow(IconData icon, String text, {String? subtitle}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: const TextStyle(fontSize: 14)),
              if (subtitle != null)
                Text(subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600])),
            ],
          ),
        ),
      ],
    );
  }
}
