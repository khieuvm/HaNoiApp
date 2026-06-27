import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/locale/app_localizations.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../../events/data/event_model.dart';
import '../../../directory/data/directory_item_model.dart';
import '../../../events/presentation/pages/event_detail_page.dart';
import '../../../directory/presentation/pages/directory_detail_page.dart';
import '../../data/weather_service.dart';
import '../../../../shared/widgets/shimmer_loading.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/app_cached_image.dart';

class GeneralPage extends StatefulWidget {
  const GeneralPage({super.key});

  @override
  State<GeneralPage> createState() => _GeneralPageState();
}

class _GeneralPageState extends State<GeneralPage> {
  WeatherData? _weather;
  List<EventModel> _upcomingEvents = [];
  List<DirectoryItemModel> _featuredPlaces = [];
  DirectoryItemModel? _suggestedPlace;
  bool _loading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    if (mounted) setState(() => _loading = true);
    await Future.wait([
      _loadWeather(),
      _loadUpcomingEvents(),
      _loadFeaturedPlaces(),
    ]);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _loadWeather() async {
    final w = await WeatherService.fetchHanoiWeather();
    if (mounted) setState(() => _weather = w);
  }

  Future<void> _loadUpcomingEvents() async {
    try {
      final res = await ApiClient.instance
          .get('/events', queryParameters: {'limit': '5', 'page': '1'});
      final data = (res.data['data'] as List?) ?? [];
      if (mounted) {
        setState(() {
          _upcomingEvents = data.map((e) => EventModel.fromJson(e)).toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _loadFeaturedPlaces() async {
    try {
      final hour = DateTime.now().hour;
      String timeOfDay;
      if (hour >= 22 || hour < 5) {
        timeOfDay = 'night';
      } else if (hour >= 17) {
        timeOfDay = 'evening';
      } else {
        timeOfDay = 'day';
      }
      final res = await ApiClient.instance.get('/directory/featured',
          queryParameters: {'timeOfDay': timeOfDay, 'limit': '6'});
      final data = (res.data as List?) ?? [];
      if (mounted) {
        setState(() {
          _featuredPlaces =
              data.map((e) => DirectoryItemModel.fromJson(Map<String, dynamic>.from(e))).toList();
          // Pick 1 random place with image for suggestion
          final withImage = _featuredPlaces.where((p) => p.imageUrl != null && p.imageUrl!.isNotEmpty).toList();
          if (withImage.isNotEmpty) {
            withImage.shuffle();
            _suggestedPlace = withImage.first;
          } else if (_featuredPlaces.isNotEmpty) {
            _featuredPlaces.shuffle();
            _suggestedPlace = _featuredPlaces.first;
          }
        });
      }
    } catch (_) {}
  }

  String _featuredSectionTitle() {
    final hour = DateTime.now().hour;
    if (hour >= 22 || hour < 5) return S.featuredNight;
    if (hour >= 17) return S.featuredEvening;
    return S.featuredDay;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadAll,
        child: CustomScrollView(
          slivers: [
            // ── Hero Header with greeting + weather ──
            SliverToBoxAdapter(
              child: _HeroHeader(
                weather: _weather,
                suggestedPlace: _suggestedPlace,
              ),
            ),
            if (_loading)
              SliverFillRemaining(
                child: Column(
                  children: [
                    Expanded(child: ShimmerList(itemCount: 4, itemHeight: 80)),
                  ],
                ),
              )
            else if (_hasError)
              SliverFillRemaining(
                child: ErrorView(
                    message: S.loadError,
                  icon: Icons.cloud_off,
                  onRetry: () {
                    setState(() { _hasError = false; });
                    _loadAll();
                  },
                ),
              )
            else
              SliverList(
                delegate: SliverChildListDelegate([
                  // Notifications
                  _SectionHeader(title: S.notifications, icon: Icons.notifications_outlined),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildNotificationCard(context),
                  ),

                  // Upcoming Events
                  if (_upcomingEvents.isNotEmpty) ...[
                    _SectionHeader(
                      title: S.upcomingEvents,
                      icon: Icons.event,
                      onSeeAll: () =>
                          _navigateTab(context, '/events'),
                    ),
                    SizedBox(
                      height: 200,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _upcomingEvents.length,
                        itemBuilder: (context, i) => _EventMiniCard(
                          event: _upcomingEvents[i],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EventDetailPage(event: _upcomingEvents[i]),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],

                  // Featured Places
                  if (_featuredPlaces.isNotEmpty) ...[
                    _SectionHeader(
                      title: _featuredSectionTitle(),
                      icon: Icons.place,
                      onSeeAll: () =>
                          _navigateTab(context, '/directory'),
                    ),
                    ..._featuredPlaces.map((p) => _PlaceTile(
                          item: p,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DirectoryDetailPage(item: p),
                            ),
                          ),
                        )),
                  ],

                  // Transport Info
                  _SectionHeader(title: S.transport, icon: Icons.directions_bus),
                  _buildTransportSection(context),

                  const SizedBox(height: 32),
                ]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(BuildContext context) {
    final theme = Theme.of(context);
    final hasUpcoming = _upcomingEvents.isNotEmpty;
    final nextEvent = hasUpcoming ? _upcomingEvents.first : null;
    final locale = localeProvider.isVi ? 'vi' : 'en';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withAlpha(80),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.primaryContainer),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.notifications_active_outlined, size: 22, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: hasUpcoming && nextEvent != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localeProvider.isVi ? 'Sự kiện sắp diễn ra' : 'Upcoming event',
                        style: TextStyle(fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        nextEvent.displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      Text(
                        DateFormat(localeProvider.isVi ? 'dd/MM • HH:mm' : 'dd MMM • HH:mm', locale).format(nextEvent.startDate),
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.notifications,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        localeProvider.isVi ? 'Không có thông báo mới' : 'No new notifications',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
          ),
          Icon(Icons.chevron_right, size: 20, color: Colors.grey[400]),
        ],
      ),
    );
  }

  Widget _buildTransportSection(BuildContext context) {
    final routes = [
      _TransportRoute('🚌', 'Bus 86', 'Sân bay Nội Bài ↔ Ga Hà Nội', '35.000₫'),
      _TransportRoute('🚌', 'Bus 17', 'Long Biên ↔ Nội Bài', '9.000₫'),
      _TransportRoute('🚇', 'Metro 2A', 'Cát Linh ↔ Hà Đông', '8.000-15.000₫'),
      _TransportRoute('🚕', 'Grab/Be', localeProvider.isVi ? 'Xe công nghệ phổ biến' : 'Popular ride-hailing', S.perKm),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: routes.asMap().entries.map((entry) {
            final r = entry.value;
            final isLast = entry.key == routes.length - 1;
            return Column(
              children: [
                ListTile(
                  leading: Text(r.emoji, style: const TextStyle(fontSize: 24)),
                  title: Text(r.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(r.route),
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(r.price,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                        )),
                  ),
                ),
                if (!isLast) const Divider(height: 1, indent: 72),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  void _navigateTab(BuildContext context, String path) {
    context.go(path);
  }
}

class _TransportRoute {
  final String emoji;
  final String name;
  final String route;
  final String price;
  _TransportRoute(this.emoji, this.name, this.route, this.price);
}

class _HeroHeader extends StatelessWidget {
  final WeatherData? weather;
  final DirectoryItemModel? suggestedPlace;
  const _HeroHeader({this.weather, this.suggestedPlace});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return S.morningGreeting;
    if (hour < 18) return S.afternoonGreeting;
    return S.eveningGreeting;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final dateFmt = localeProvider.isVi ? 'EEEE, dd/MM • HH:mm' : 'EEEE, dd MMMM • HH:mm';
    final localeName = localeProvider.isVi ? 'vi' : 'en';
    final timeStr = DateFormat(dateFmt, localeName).format(now);

    final hasImage = suggestedPlace?.imageUrl != null && suggestedPlace!.imageUrl!.isNotEmpty;

    const double suggestionOverlap = 40;

    return Column(
      children: [
        // ── Background + Content ──
        Stack(
          children: [
            // Background: place image or gradient
            if (hasImage)
              Positioned.fill(
                child: AppCachedImage(
                  imageUrl: suggestedPlace!.imageUrl,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            else
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withAlpha(200),
                        theme.colorScheme.tertiary,
                      ],
                    ),
                  ),
                ),
              ),
            // Dark overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withAlpha(hasImage ? 100 : 0),
                      Colors.black.withAlpha(hasImage ? 160 : 0),
                    ],
                  ),
                ),
              ),
            ),
            // Content
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, weather != null ? suggestionOverlap + 20 : 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            timeStr,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withAlpha(200),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            S.heroSubtitle,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withAlpha(220),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (weather != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            '${weather!.temperature.round()}°',
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            weather!.weatherDescription,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withAlpha(200),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        // ── Suggestion card overlapping header ──
        if (weather != null)
          Transform.translate(
            offset: const Offset(0, -suggestionOverlap),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: _WeatherInfoBlock(weather: weather!, suggestedPlace: suggestedPlace),
            ),
          ),
      ],
    );
  }
}

class _WeatherInfoBlock extends StatelessWidget {
  final WeatherData weather;
  final DirectoryItemModel? suggestedPlace;
  const _WeatherInfoBlock({required this.weather, this.suggestedPlace});

  String _suggestion() {
    final code = weather.weatherCode;
    final temp = weather.temperature;
    final hour = DateTime.now().hour;
    final isNight = hour >= 22 || hour < 5;
    final isEvening = hour >= 17 && hour < 22;
    final vi = localeProvider.isVi;

    // Use single suggested place
    final placeTip = suggestedPlace?.displayName ?? '';

    // Severe weather — stay indoors regardless of time
    if (code >= 95) {
      return vi
          ? '⛈️ Giông bão ngoài trời — hãy ở trong nhà và thưởng thức cà phê trứng nhé!'
          : '⛈️ Storm outside — stay indoors and enjoy some egg coffee!';
    }
    if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) {
      if (isEvening || isNight) {
        return vi
            ? '🌧️ Mưa tối nay${placeTip.isNotEmpty ? ' — ngồi ấm cúng ở $placeTip nhé!' : ' — tìm quán ấm cúng để ngồi nhé!'}'
            : '🌧️ Rainy tonight${placeTip.isNotEmpty ? ' — cozy up at $placeTip!' : ' — find a cozy spot to relax!'}';
      }
      return vi
          ? '🌧️ Trời mưa rồi${placeTip.isNotEmpty ? ' — ghé $placeTip trú mưa thì tuyệt!' : ' — tìm quán ấm cúng để trú mưa nhé!'}'
          : '🌧️ It\'s raining${placeTip.isNotEmpty ? ' — take shelter at $placeTip!' : ' — find a cozy café to wait it out!'}';
    }

    // Night (22h-5h)
    if (isNight) {
      if (placeTip.isNotEmpty) {
        return vi
            ? '🌙 Đêm Hà Nội lung linh — thử ghé $placeTip cho buổi tối trọn vẹn!'
            : '🌙 Hanoi nights are magical — try $placeTip for a perfect evening!';
      }
      return vi
          ? '🌙 Đêm Hà Nội lung linh — khám phá bar rooftop hay tour đêm phố cổ nhé!'
          : '🌙 Hanoi nights are magical — explore a rooftop bar or Old Quarter night tour!';
    }

    // Evening (17h-22h)
    if (isEvening) {
      if (temp >= 35) {
        return vi
            ? '🌆 Tối mát mẻ hơn rồi${placeTip.isNotEmpty ? ' — ghé $placeTip giải nhiệt nào!' : ' — ra ngoài hóng gió Hồ Tây nhé!'}'
            : '🌆 Cooler evening${placeTip.isNotEmpty ? ' — head to $placeTip to cool off!' : ' — catch the breeze by West Lake!'}';
      }
      if (placeTip.isNotEmpty) {
        return vi
            ? '🌆 Buổi tối Hà Nội thật tuyệt — đi $placeTip cho buổi tối vui nhé!'
            : '🌆 Beautiful Hanoi evening — visit $placeTip for a great night out!';
      }
      return vi
          ? '🌆 Buổi tối Hà Nội thật tuyệt — ăn tối phố cổ hay café view đêm nhé!'
          : '🌆 Beautiful Hanoi evening — enjoy dinner in the Old Quarter or a café with night views!';
    }

    // Daytime
    if (code >= 51 && code <= 55) {
      return vi
          ? '🌦️ Mưa phùn nhẹ${placeTip.isNotEmpty ? ' — mang ô và ghé $placeTip thôi!' : ' — mang ô và dạo phố cổ thôi!'}'
          : '🌦️ Light drizzle${placeTip.isNotEmpty ? ' — grab an umbrella and visit $placeTip!' : ' — grab an umbrella and stroll the Old Quarter!'}';
    }
    if (code == 45 || code == 48) {
      return vi
          ? '🌫️ Sương mù lãng mạn${placeTip.isNotEmpty ? ' — ghé $placeTip ngắm cảnh nhé!' : ' — dạo bộ quanh Hồ Gươm nhé!'}'
          : '🌫️ Romantic foggy day${placeTip.isNotEmpty ? ' — visit $placeTip for scenic views!' : ' — take a walk around Hoan Kiem Lake!'}';
    }
    if (temp >= 35) {
      return vi
          ? '🥵 Nóng quá!${placeTip.isNotEmpty ? ' Ghé $placeTip giải nhiệt nào!' : ' Tìm quán nước mát hay TTTM giải nhiệt nào!'}'
          : '🥵 So hot!${placeTip.isNotEmpty ? ' Cool off at $placeTip!' : ' Find a cold drink or a shopping mall to cool down!'}';
    }
    if (temp <= 15) {
      return vi
          ? '🧣 Se lạnh${placeTip.isNotEmpty ? ' — ghé $placeTip thưởng thức món nóng nhé!' : ' — thời tiết hoàn hảo cho phở nóng hổi!'}'
          : '🧣 Chilly${placeTip.isNotEmpty ? ' — warm up at $placeTip!' : ' — perfect weather for a hot bowl of pho!'}';
    }
    if (code <= 2) {
      return vi
          ? '☀️ Trời đẹp quá${placeTip.isNotEmpty ? ' — đi $placeTip khám phá thôi!' : ' — ra ngoài tham quan Hà Nội thôi!'}'
          : '☀️ Beautiful day${placeTip.isNotEmpty ? ' — explore $placeTip!' : ' — get out and explore Hanoi!'}';
    }
    return vi
        ? '⛅ Trời mát mẻ${placeTip.isNotEmpty ? ' — rất hợp để ghé $placeTip!' : ' — rất hợp để khám phá Hà Nội!'}'
        : '⛅ Nice weather${placeTip.isNotEmpty ? ' — perfect for visiting $placeTip!' : ' — perfect for exploring Hanoi!'}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // Suggestion
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Text(
              _suggestion(),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
          // Divider
          Divider(
            height: 1,
            thickness: 0.5,
            color: theme.colorScheme.outlineVariant,
          ),
          // Stats row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _buildStat(
                    icon: Icons.water_drop_outlined,
                    value: '${weather.humidity}%',
                    color: Colors.blue,
                    theme: theme,
                  ),
                  _buildDivider(theme),
                  _buildStat(
                    icon: Icons.air,
                    value: '${weather.windSpeed.round()} km/h',
                    color: Colors.teal,
                    theme: theme,
                  ),
                  _buildDivider(theme),
                  _buildStat(
                    icon: Icons.thunderstorm_outlined,
                    value: '${weather.precipitationProbability}%',
                    color: Colors.indigo,
                    theme: theme,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element is OK — used by parent
  Widget _buildStat({
    required IconData icon,
    required String value,
    required Color color,
    required ThemeData theme,
  }) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(ThemeData theme) {
    return VerticalDivider(
      width: 1,
      thickness: 0.5,
      color: theme.colorScheme.outlineVariant,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onSeeAll;
  const _SectionHeader({required this.title, required this.icon, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const Spacer(),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              child: Text(S.seeAll),
            ),
        ],
      ),
    );
  }
}

class _EventMiniCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;
  const _EventMiniCard({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = localeProvider.isVi ? 'vi' : 'en';
    final dateStr = DateFormat(localeProvider.isVi ? 'dd/MM' : 'dd MMM', locale).format(event.startDate);
    final timeStr = DateFormat('HH:mm').format(event.startDate);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 170,
        margin: const EdgeInsets.only(right: 12, bottom: 8, top: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: event.imageUrl != null
                  ? AppCachedImage(
                      imageUrl: event.imageUrl,
                      width: double.infinity,
                      height: 95,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: double.infinity,
                      height: 95,
                      color: theme.colorScheme.primaryContainer,
                      child: Center(
                        child: Icon(Icons.event, size: 28, color: theme.colorScheme.primary),
                      ),
                    ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.displayTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, height: 1.3),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$dateStr • $timeStr',
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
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

class _PlaceTile extends StatelessWidget {
  final DirectoryItemModel item;
  final VoidCallback onTap;
  const _PlaceTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: theme.colorScheme.primaryContainer,
            child:
                Icon(Icons.place, color: theme.colorScheme.primary),
          ),
          title: Text(item.displayName,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: item.displayAddress.isNotEmpty
              ? Text(item.displayAddress, maxLines: 1, overflow: TextOverflow.ellipsis)
              : null,
          trailing: item.rating != null
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star, size: 16, color: Colors.amber[700]),
                    const SizedBox(width: 2),
                    Text(item.rating!.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                )
              : const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
