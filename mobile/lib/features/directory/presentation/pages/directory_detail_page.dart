import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/locale/app_localizations.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../data/directory_item_model.dart';
import '../../../../shared/widgets/app_cached_image.dart';

class DirectoryDetailPage extends StatefulWidget {
  final DirectoryItemModel item;
  const DirectoryDetailPage({super.key, required this.item});

  @override
  State<DirectoryDetailPage> createState() => _DirectoryDetailPageState();
}

class _DirectoryDetailPageState extends State<DirectoryDetailPage> {
  List<DirectoryItemModel> _similarItems = [];
  int _currentImagePage = 0;
  late PageController _pageController;

  DirectoryItemModel get item => widget.item;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadSimilar();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadSimilar() async {
    try {
      final res = await ApiClient.instance.get('/directory/${item.id}/similar');
      final data = (res.data as List?) ?? [];
      if (mounted) {
        setState(() {
          _similarItems = data.map((e) => DirectoryItemModel.fromJson(Map<String, dynamic>.from(e))).toList();
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allImages = <String>[
      if (item.imageUrl != null) item.imageUrl!,
      ...item.images.where((url) => url != item.imageUrl),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                item.displayName,
                style: const TextStyle(shadows: [Shadow(blurRadius: 8, color: Colors.black54)]),
              ),
              background: allImages.isNotEmpty
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          itemCount: allImages.length,
                          onPageChanged: (i) => setState(() => _currentImagePage = i),
                          itemBuilder: (context, i) => GestureDetector(
                            onTap: () => _showFullImage(context, allImages, i),
                            child: AppCachedImage(imageUrl: allImages[i], fit: BoxFit.cover),
                          ),
                        ),
                        if (allImages.length > 1)
                          Positioned(
                            bottom: 48,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_currentImagePage + 1}/${allImages.length}',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                      ],
                    )
                  : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.tertiary,
                          ],
                        ),
                      ),
                      child: const Center(
                        child: Icon(Icons.place, size: 80, color: Colors.white38),
                      ),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rating + Category + Price
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      if (item.rating != null)
                        _InfoChip(
                          icon: Icons.star,
                          iconColor: Colors.amber[700]!,
                          label: item.rating!.toStringAsFixed(1),
                        ),
                      if (item.categoryName.isNotEmpty)
                        _InfoChip(
                          icon: Icons.category,
                          iconColor: theme.colorScheme.primary,
                          label: item.categoryName,
                        ),
                      if (item.priceLevelText.isNotEmpty)
                        _InfoChip(
                          icon: Icons.attach_money,
                          iconColor: Colors.green[700]!,
                          label: item.priceLevelText,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Address
                  if (item.displayAddress.isNotEmpty) ...[
                    _DetailRow(
                      icon: Icons.location_on,
                      title: localeProvider.isVi ? 'Địa chỉ' : 'Address',
                      content: item.displayAddress,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Phone
                  if (item.phone != null) ...[
                    _DetailRow(
                      icon: Icons.phone,
                      title: localeProvider.isVi ? 'Điện thoại' : 'Phone',
                      content: item.phone!,
                      onTap: () => _launchUrl('tel:${item.phone}'),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Website
                  if (item.website != null) ...[
                    _DetailRow(
                      icon: Icons.language,
                      title: 'Website',
                      content: item.website!,
                      isLink: true,
                      onTap: () => _launchUrl(item.website!),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Hours
                  if (item.hours != null && item.hours!.isNotEmpty) ...[
                    Text(S.hours,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _HoursTable(hours: item.hours!),
                    const SizedBox(height: 16),
                  ],

                  // Description
                  if (item.description != null) ...[
                    Text(localeProvider.isVi ? 'Mô tả' : 'Description',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(item.displayDescription, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 24),
                  ],

                  // ── Similar Businesses ──
                  if (_similarItems.isNotEmpty) ...[
                    Text(S.similarPlaces,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    ...List.generate(_similarItems.length, (i) {
                      final s = _similarItems[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => DirectoryDetailPage(item: s)),
                          ),
                          leading: SizedBox(
                            width: 48,
                            height: 48,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: s.imageUrl != null
                                  ? AppCachedImage(imageUrl: s.imageUrl, fit: BoxFit.cover, width: 48)
                                  : Container(
                                      color: theme.colorScheme.primaryContainer,
                                      child: Center(child: Text(s.category?['icon'] ?? '📍', style: const TextStyle(fontSize: 20))),
                                    ),
                            ),
                          ),
                          title: Text(s.displayName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: s.displayAddress.isNotEmpty ? Text(s.displayAddress, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)) : null,
                          trailing: s.rating != null
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.star, size: 14, color: Colors.amber[700]),
                                    const SizedBox(width: 2),
                                    Text(s.rating!.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  ],
                                )
                              : null,
                        ),
                      );
                    }),
                  ],

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: (item.phone != null || item.hasLocation)
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    if (item.phone != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _launchUrl('tel:${item.phone}'),
                          icon: const Icon(Icons.phone),
                          label: Text(S.call),
                        ),
                      ),
                    if (item.phone != null && item.hasLocation) const SizedBox(width: 12),
                    if (item.hasLocation)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _launchUrl(
                              'https://maps.apple.com/?q=${item.displayName}&ll=${item.lat},${item.lng}'),
                          icon: const Icon(Icons.directions),
                          label: Text(S.getDirections),
                        ),
                      ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  void _showFullImage(BuildContext context, List<String> images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenGallery(images: images, initialIndex: initialIndex),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  const _InfoChip({required this.icon, required this.iconColor, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(120),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final bool isLink;
  final VoidCallback? onTap;

  const _DetailRow({
    required this.icon,
    required this.title,
    required this.content,
    this.isLink = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: Colors.grey[600])),
                const SizedBox(height: 2),
                Text(
                  content,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isLink ? theme.colorScheme.primary : null,
                    decoration: isLink ? TextDecoration.underline : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HoursTable extends StatelessWidget {
  final Map<String, dynamic> hours;
  const _HoursTable({required this.hours});

  static const _dayNames = {
    'mon': 'Thứ 2',
    'tue': 'Thứ 3',
    'wed': 'Thứ 4',
    'thu': 'Thứ 5',
    'fri': 'Thứ 6',
    'sat': 'Thứ 7',
    'sun': 'CN',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: _dayNames.entries.map((entry) {
          final time = hours[entry.key]?.toString() ?? '—';
          final isClosed = time.toLowerCase().contains('đóng');
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 60,
                  child: Text(entry.value,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  child: Text(
                    time,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isClosed ? Colors.red[400] : null,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FullScreenGallery extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  const _FullScreenGallery({required this.images, required this.initialIndex});

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late PageController _controller;
  late int _current;

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text('${_current + 1} / ${widget.images.length}', style: const TextStyle(fontSize: 14)),
        centerTitle: true,
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        onPageChanged: (i) => setState(() => _current = i),
        itemBuilder: (context, i) => InteractiveViewer(
          child: Center(
            child: AppCachedImage(imageUrl: widget.images[i], fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
