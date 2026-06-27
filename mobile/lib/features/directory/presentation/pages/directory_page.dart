import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/locale/app_localizations.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../data/directory_item_model.dart';
import 'directory_detail_page.dart';
import '../../../../shared/widgets/shimmer_loading.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/app_cached_image.dart';

class DirectoryPage extends StatefulWidget {
  const DirectoryPage({super.key});

  @override
  State<DirectoryPage> createState() => _DirectoryPageState();
}

class _DirectoryPageState extends State<DirectoryPage> {
  List<DirectoryItemModel> _items = [];
  List<Map<String, dynamic>> _parentCategories = [];
  String? _selectedParentId;
  Set<String> _selectedSubIds = {};
  bool _loading = true;
  bool _hasError = false;
  bool _loadingMore = false;
  int _page = 1;
  int _totalPages = 1;
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadItems();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_loadingMore &&
        _page < _totalPages) {
      _loadMore();
    }
  }

  Future<void> _loadCategories() async {
    try {
      final res = await ApiClient.instance.get('/directory/categories');
      final data = (res.data as List?) ?? [];
      if (mounted) {
        setState(() {
          _parentCategories = data.map((e) => Map<String, dynamic>.from(e)).toList();
          // Push "Other Services" / "Dịch vụ khác" to the end
          _parentCategories.sort((a, b) {
            final aSlug = (a['slug'] ?? a['name'] ?? '').toString().toLowerCase();
            final bSlug = (b['slug'] ?? b['name'] ?? '').toString().toLowerCase();
            final aIsOther = aSlug.contains('other') || aSlug.contains('khác') || (a['nameVi'] ?? '').toString().contains('khác');
            final bIsOther = bSlug.contains('other') || bSlug.contains('khác') || (b['nameVi'] ?? '').toString().contains('khác');
            if (aIsOther && !bIsOther) return 1;
            if (!aIsOther && bIsOther) return -1;
            return 0;
          });
        });
      }
    } catch (_) {}
  }

  List<Map<String, dynamic>> get _selectedSubCategories {
    if (_selectedParentId == null) return [];
    final parent = _parentCategories.firstWhere(
      (c) => c['id'] == _selectedParentId,
      orElse: () => <String, dynamic>{},
    );
    final children = parent['children'] as List?;
    if (children == null) return [];
    return children.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> _loadItems({bool refresh = false}) async {
    if (refresh) _page = 1;
    if (mounted) setState(() => _loading = true);
    try {
      final params = <String, dynamic>{'page': '$_page', 'limit': '20'};
      if (_selectedSubIds.isNotEmpty) {
        params['categoryId'] = _selectedSubIds.join(',');
      } else if (_selectedParentId != null) {
        params['categoryId'] = _selectedParentId!;
      }
      final search = _searchController.text.trim();
      if (search.isNotEmpty) params['search'] = search;

      final res = await ApiClient.instance.get('/directory', queryParameters: params);
      final data = (res.data['data'] as List?) ?? [];
      if (mounted) {
        setState(() {
          _items = data.map((e) => DirectoryItemModel.fromJson(e)).toList();
          _totalPages = res.data['totalPages'] ?? 1;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _loading = false; if (_page == 1) _hasError = true; });
    }
  }

  Future<void> _loadMore() async {
    if (mounted) setState(() => _loadingMore = true);
    _page++;
    try {
      final params = <String, dynamic>{'page': '$_page', 'limit': '20'};
      if (_selectedSubIds.isNotEmpty) {
        params['categoryId'] = _selectedSubIds.join(',');
      } else if (_selectedParentId != null) {
        params['categoryId'] = _selectedParentId!;
      }
      final search = _searchController.text.trim();
      if (search.isNotEmpty) params['search'] = search;

      final res = await ApiClient.instance.get('/directory', queryParameters: params);
      final data = (res.data['data'] as List?) ?? [];
      if (mounted) {
        setState(() {
          _items.addAll(data.map((e) => DirectoryItemModel.fromJson(e)));
          _totalPages = res.data['totalPages'] ?? 1;
          _loadingMore = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subs = _selectedSubCategories;
    return Scaffold(
      appBar: AppBar(
        title: Text(S.directory),
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: S.search,
                hintStyle: const TextStyle(fontSize: 14),
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(8),
                        onPressed: () {
                          _searchController.clear();
                          _debounce?.cancel();
                          _loadItems(refresh: true);
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 300), () {
                  _loadItems(refresh: true);
                });
                setState(() {}); // update suffixIcon visibility
              },
            ),
          ),
          // Parent category chips
          if (_parentCategories.isNotEmpty)
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _buildChip(
                      label: S.all,
                      selected: _selectedParentId == null,
                      onTap: () {
                        setState(() { _selectedParentId = null; _selectedSubIds = {}; });
                        _loadItems(refresh: true);
                      },
                      theme: theme,
                    ),
                  ),
                  ..._parentCategories.map((cat) {
                    final isSelected = _selectedParentId == cat['id'];
                    final icon = cat['icon'] ?? '';
                    final label = localeProvider.isVi ? (cat['nameVi'] ?? cat['name'] ?? '') : (cat['name'] ?? '');
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _buildChip(
                        label: '$icon $label'.trim(),
                        selected: isSelected,
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedParentId = null;
                              _selectedSubIds = {};
                            } else {
                              _selectedParentId = cat['id'];
                              _selectedSubIds = {};
                            }
                          });
                          _loadItems(refresh: true);
                        },
                        theme: theme,
                      ),
                    );
                  }),
                ],
              ),
            ),
          // Subcategory chips (only shown when parent selected)
          if (subs.isNotEmpty)
            SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _buildChip(
                      label: S.all,
                      selected: _selectedSubIds.isEmpty,
                      onTap: () {
                        setState(() => _selectedSubIds = {});
                        _loadItems(refresh: true);
                      },
                      theme: theme,
                      small: true,
                    ),
                  ),
                  ...subs.map((sub) {
                    final icon = sub['icon'] ?? '';
                    final label = localeProvider.isVi ? (sub['nameVi'] ?? sub['name'] ?? '') : (sub['name'] ?? '');
                    final subId = sub['id'] as String;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _buildChip(
                        label: '$icon $label'.trim(),
                        selected: _selectedSubIds.contains(subId),
                        onTap: () {
                          setState(() {
                            if (_selectedSubIds.contains(subId)) {
                              _selectedSubIds.remove(subId);
                            } else {
                              _selectedSubIds.add(subId);
                            }
                          });
                          _loadItems(refresh: true);
                        },
                        theme: theme,
                        small: true,
                      ),
                    );
                  }),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Expanded(
            child: _loading
                ? const ShimmerList(itemHeight: 100)
                : _hasError
                    ? ErrorView(
                        message: S.loadError,
                        icon: Icons.cloud_off,
                        onRetry: () {
                          setState(() { _hasError = false; });
                          _loadItems(refresh: true);
                        },
                      )
                    : _items.isEmpty
                        ? ErrorView.empty(message: S.noResults, icon: Icons.search_off)
                    : RefreshIndicator(
                        onRefresh: () => _loadItems(refresh: true),
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: _items.length + (_loadingMore ? 1 : 0),
                          itemBuilder: (context, i) {
                            if (i >= _items.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }
                            return _DirectoryCard(
                              item: _items[i],
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      DirectoryDetailPage(item: _items[i]),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required ThemeData theme,
    bool small = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: small ? 10 : 12, vertical: small ? 2 : 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: selected ? null : Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey[800],
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            fontSize: small ? 11 : 12,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}

class _DirectoryCard extends StatelessWidget {
  final DirectoryItemModel item;
  final VoidCallback onTap;

  const _DirectoryCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 120,
          child: Row(
            children: [
              // Left: Info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.displayName,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (item.displayAddress.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 13, color: Colors.grey[500]),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                item.displayAddress,
                                style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600], fontSize: 11),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const Spacer(),
                      Row(
                        children: [
                          if (item.categoryName.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.categoryName,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSecondaryContainer,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          if (item.priceLevelText.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Text(item.priceLevelText,
                                style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                          const Spacer(),
                          if (item.rating != null) ...[
                            Icon(Icons.star, size: 14, color: Colors.amber[700]),
                            const SizedBox(width: 2),
                            Text(
                              item.rating!.toStringAsFixed(1),
                              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Right: Image
              SizedBox(
                width: 120,
                height: 120,
                child: item.imageUrl != null
                    ? AppCachedImage(imageUrl: item.imageUrl, fit: BoxFit.cover, width: 120)
                    : Container(
                        color: theme.colorScheme.primaryContainer,
                        child: Center(
                          child: Text(
                            item.category?['icon'] ?? '📍',
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
