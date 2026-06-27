import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/locale/app_localizations.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../data/event_model.dart';
import 'event_detail_page.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../shared/widgets/shimmer_loading.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/app_cached_image.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  List<EventModel> _events = [];
  List<Map<String, dynamic>> _categories = [];
  String? _selectedCategoryId;
  bool _loading = true;
  bool _hasError = false;
  int _page = 1;
  int _totalPages = 1;
  bool _loadingMore = false;

  // Calendar view state
  bool _isCalendarView = false;
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDate = DateTime.now();
  List<EventModel> _dateEvents = [];
  bool _dateLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadEvents();
  }

  Future<void> _loadCategories() async {
    try {
      final res = await ApiClient.instance.get('/events', queryParameters: {
        'limit': '100',
      });
      final events = (res.data['data'] as List?) ?? [];
      final cats = <String, Map<String, dynamic>>{};
      for (final e in events) {
        final cat = e['category'];
        if (cat != null && cat['id'] != null) {
          cats[cat['id']] = Map<String, dynamic>.from(cat);
        }
      }
      if (mounted) setState(() => _categories = cats.values.toList());
    } catch (_) {}
  }

  Future<void> _loadEvents({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      if (mounted) setState(() => _loading = true);
    }
    try {
      final params = <String, dynamic>{
        'page': _page.toString(),
        'limit': '20',
      };
      if (_selectedCategoryId != null) {
        params['categoryId'] = _selectedCategoryId!;
      }
      final res = await ApiClient.instance.get('/events', queryParameters: params);
      final list = ((res.data['data'] as List?) ?? [])
          .map((e) => EventModel.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) {
        setState(() {
          if (refresh || _page == 1) {
            _events = list;
          } else {
            _events.addAll(list);
          }
          _totalPages = res.data['totalPages'] ?? 1;
          _loading = false;
          _loadingMore = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
          if (_page == 1) _hasError = true;
        });
      }
    }
  }

  void _onCategoryChanged(String? categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
      _page = 1;
    });
    if (_isCalendarView) {
      _loadEventsByDate(_selectedDate);
    } else {
      _loadEvents(refresh: true);
    }
  }

  void _loadMore() {
    if (_loadingMore || _page >= _totalPages) return;
    _page++;
    _loadingMore = true;
    _loadEvents();
  }

  Future<void> _loadEventsByDate(DateTime date) async {
    setState(() => _dateLoading = true);
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final params = <String, dynamic>{
        'date': dateStr,
        'limit': '100',
      };
      if (_selectedCategoryId != null) {
        params['categoryId'] = _selectedCategoryId!;
      }
      final res = await ApiClient.instance.get('/events', queryParameters: params);
      final list = ((res.data['data'] as List?) ?? [])
          .map((e) => EventModel.fromJson(e as Map<String, dynamic>))
          .toList();
      // Sort by time
      list.sort((a, b) => a.startDate.compareTo(b.startDate));
      if (mounted) setState(() { _dateEvents = list; _dateLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _dateEvents = []; _dateLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localeProvider.isVi ? 'Sự kiện Hà Nội' : 'Hanoi Events'),
        actions: [
          IconButton(
            icon: Icon(_isCalendarView ? Icons.view_list_rounded : Icons.calendar_month_rounded, size: 22),
            tooltip: _isCalendarView
                ? (localeProvider.isVi ? 'Xem danh sách' : 'List view')
                : (localeProvider.isVi ? 'Xem lịch' : 'Calendar view'),
            onPressed: () {
              setState(() {
                _isCalendarView = !_isCalendarView;
                if (_isCalendarView) {
                  _loadEventsByDate(_selectedDate);
                }
              });
            },
          ),
        ],
        bottom: _categories.isNotEmpty
            ? PreferredSize(
                preferredSize: const Size.fromHeight(36),
                child: Container(
                  height: 36,
                  alignment: Alignment.centerLeft,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _buildChip(
                          label: S.all,
                          selected: _selectedCategoryId == null,
                          onTap: () => _onCategoryChanged(null),
                          theme: theme,
                        ),
                      ),
                      ..._categories.map((cat) {
                        final isSelected = _selectedCategoryId == cat['id'];
                        final label = localeProvider.isVi
                            ? (cat['nameVi'] ?? cat['name'] ?? '')
                            : (cat['name'] ?? '');
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _buildChip(
                            label: label,
                            selected: isSelected,
                            onTap: () => _onCategoryChanged(isSelected ? null : cat['id']),
                            theme: theme,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              )
            : null,
      ),
      body: _isCalendarView ? _buildCalendarView(theme) : _buildListView(theme),
    );
  }

  Widget _buildListView(ThemeData theme) {
    if (_loading) return const ShimmerList(itemHeight: 120);
    if (_hasError) {
      return ErrorView(
        message: S.loadError,
        icon: Icons.cloud_off,
        onRetry: () {
          setState(() { _hasError = false; });
          _loadEvents(refresh: true);
        },
      );
    }
    if (_events.isEmpty) return ErrorView.empty(message: S.noResults, icon: Icons.event_busy);
    return RefreshIndicator(
      onRefresh: () => _loadEvents(refresh: true),
      child: NotificationListener<ScrollNotification>(
        onNotification: (scroll) {
          if (scroll.metrics.pixels >= scroll.metrics.maxScrollExtent - 200) {
            _loadMore();
          }
          return false;
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: _events.length + (_loadingMore ? 1 : 0),
          itemBuilder: (context, i) {
            if (i >= _events.length) {
              return const Center(
                  child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ));
            }
            return _EventCard(
              event: _events[i],
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => EventDetailPage(event: _events[i]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCalendarView(ThemeData theme) {
    final locale = localeProvider.isVi ? 'vi' : 'en';
    return Column(
      children: [
        TableCalendar(
          firstDay: DateTime.utc(2024, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: _focusedDate,
          selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDate = selectedDay;
              _focusedDate = focusedDay;
            });
            _loadEventsByDate(selectedDay);
          },
          onPageChanged: (focusedDay) {
            _focusedDate = focusedDay;
          },
          locale: locale,
          startingDayOfWeek: StartingDayOfWeek.monday,
          calendarFormat: CalendarFormat.month,
          availableCalendarFormats: const {CalendarFormat.month: ''},
          headerStyle: HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            titleTextStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            leftChevronIcon: Icon(Icons.chevron_left, color: theme.colorScheme.primary),
            rightChevronIcon: Icon(Icons.chevron_right, color: theme.colorScheme.primary),
          ),
          calendarStyle: CalendarStyle(
            todayDecoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(60),
              shape: BoxShape.circle,
            ),
            todayTextStyle: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
            selectedDecoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
            selectedTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            weekendTextStyle: TextStyle(color: theme.colorScheme.error),
            outsideDaysVisible: false,
          ),
          daysOfWeekStyle: DaysOfWeekStyle(
            weekdayStyle: TextStyle(fontSize: 12, color: Colors.grey[600]),
            weekendStyle: TextStyle(fontSize: 12, color: theme.colorScheme.error),
          ),
        ),
        const Divider(height: 1),
        // Date header
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
          child: Row(
            children: [
              Icon(Icons.event, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                DateFormat(localeProvider.isVi ? 'EEEE, dd/MM/yyyy' : 'EEEE, dd MMMM yyyy', locale).format(_selectedDate),
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[800]),
              ),
            ],
          ),
        ),
        // Events list for selected date
        Expanded(
          child: _dateLoading
              ? const Center(child: CircularProgressIndicator())
              : _dateEvents.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.event_busy, size: 40, color: Colors.grey[400]),
                          const SizedBox(height: 8),
                          Text(
                            localeProvider.isVi ? 'Không có sự kiện' : 'No events',
                            style: TextStyle(color: Colors.grey[500], fontSize: 14),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      itemCount: _dateEvents.length,
                      itemBuilder: (context, i) {
                        return _CalendarEventTile(
                          event: _dateEvents[i],
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => EventDetailPage(event: _dateEvents[i]),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
  Widget _buildChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
            fontSize: 12,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;
  const _EventCard({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = localeProvider.isVi ? 'vi' : 'en';
    final dayStr = DateFormat('dd').format(event.startDate);
    final monthStr = DateFormat('MMM', locale).format(event.startDate).toUpperCase();
    final timeStr = DateFormat('HH:mm').format(event.startDate);
    final dateStr = DateFormat(localeProvider.isVi ? 'dd/MM/yyyy' : 'EEE dd MMMM yyyy', locale).format(event.startDate);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Large image with date badge overlay ──
            Stack(
              children: [
                event.imageUrl != null
                    ? AppCachedImage(
                        imageUrl: event.imageUrl,
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: double.infinity,
                        height: 180,
                        color: theme.colorScheme.primaryContainer,
                        child: Center(
                          child: Icon(Icons.event, size: 48, color: theme.colorScheme.primary.withAlpha(100)),
                        ),
                      ),
                // Date badge — top left
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Text(dayStr,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white, height: 1)),
                        Text(monthStr,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
                // Price badge — top right
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: event.price == 'Free' ? Colors.green : Colors.black87,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      event.price == 'Free' ? (localeProvider.isVi ? 'Miễn phí' : 'Free') : event.price,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            // ── Event details ──
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    event.displayTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, height: 1.3),
                  ),
                  const SizedBox(height: 8),
                  // Time
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 15, color: theme.colorScheme.primary),
                      const SizedBox(width: 5),
                      Text('$dateStr • $timeStr',
                          style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                    ],
                  ),
                  const SizedBox(height: 5),
                  // Location
                  if (event.displayLocation.isNotEmpty)
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 15, color: theme.colorScheme.primary),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            event.displayLocation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  // Category chip
                  if (event.categoryName.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withAlpha(150),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        event.categoryName,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: theme.colorScheme.primary),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarEventTile extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;
  const _CalendarEventTile({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeStr = DateFormat('HH:mm').format(event.startDate);
    final endTimeStr = event.endDate != null ? DateFormat('HH:mm').format(event.endDate!) : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              // Time column
              SizedBox(
                width: 52,
                child: Column(
                  children: [
                    Text(timeStr, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                    if (endTimeStr != null)
                      Text(endTimeStr, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                  ],
                ),
              ),
              Container(width: 3, height: 40, margin: const EdgeInsets.symmetric(horizontal: 8), decoration: BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(2))),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 2),
                    if (event.displayLocation.isNotEmpty)
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 12, color: Colors.grey[500]),
                          const SizedBox(width: 3),
                          Expanded(child: Text(event.displayLocation, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Colors.grey[600]))),
                        ],
                      ),
                  ],
                ),
              ),
              // Thumbnail
              if (event.imageUrl != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: AppCachedImage(imageUrl: event.imageUrl, width: 44, height: 44, fit: BoxFit.cover),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
