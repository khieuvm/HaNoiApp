import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/locale/app_localizations.dart';
import '../../../events/data/event_model.dart';
import '../../../offers/data/offer_model.dart';
import '../../../directory/data/directory_item_model.dart';
import '../../../events/presentation/pages/event_detail_page.dart';
import '../../../offers/presentation/pages/offer_detail_page.dart';
import '../../../directory/presentation/pages/directory_detail_page.dart';

class SavedPage extends StatefulWidget {
  const SavedPage({super.key});

  @override
  State<SavedPage> createState() => _SavedPageState();
}

class _SavedPageState extends State<SavedPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<EventModel> _events = [];
  List<OfferModel> _offers = [];
  List<DirectoryItemModel> _places = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    if (mounted) setState(() => _loading = true);
    await Future.wait([_loadEvents(), _loadOffers(), _loadPlaces()]);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _loadEvents() async {
    try {
      final res = await ApiClient.instance.get('/saved/events');
      final data = (res.data as List?) ?? [];
      if (mounted) {
        setState(() => _events = data.map((e) => EventModel.fromJson(e)).toList());
      }
    } catch (_) {}
  }

  Future<void> _loadOffers() async {
    try {
      final res = await ApiClient.instance.get('/saved/offers');
      final data = (res.data as List?) ?? [];
      if (mounted) {
        setState(() => _offers = data.map((e) => OfferModel.fromJson(e)).toList());
      }
    } catch (_) {}
  }

  Future<void> _loadPlaces() async {
    try {
      final res = await ApiClient.instance.get('/saved/directory');
      final data = (res.data as List?) ?? [];
      if (mounted) {
        setState(() => _places = data.map((e) => DirectoryItemModel.fromJson(e)).toList());
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.saved),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: const Icon(Icons.event), text: '${S.savedEvents} (${_events.length})'),
            Tab(icon: const Icon(Icons.local_offer), text: '${S.savedOffers} (${_offers.length})'),
            Tab(icon: const Icon(Icons.place), text: '${S.savedPlaces} (${_places.length})'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildEventsList(),
                _buildOffersList(),
                _buildPlacesList(),
              ],
            ),
    );
  }

  Widget _buildEventsList() {
    if (_events.isEmpty) return _buildEmpty(S.noSavedItems);
    return RefreshIndicator(
      onRefresh: _loadEvents,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _events.length,
        itemBuilder: (context, i) {
          final event = _events[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(Icons.event, color: Theme.of(context).colorScheme.primary),
              ),
              title: Text(event.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(event.location ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EventDetailPage(event: event)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOffersList() {
    if (_offers.isEmpty) return _buildEmpty(S.noSavedItems);
    return RefreshIndicator(
      onRefresh: _loadOffers,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _offers.length,
        itemBuilder: (context, i) {
          final offer = _offers[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.pink.withAlpha(30),
                child: const Icon(Icons.local_offer, color: Colors.pink),
              ),
              title: Text(offer.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(offer.merchant ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: offer.discount != null
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red, borderRadius: BorderRadius.circular(8)),
                      child: Text(offer.discount!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    )
                  : const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => OfferDetailPage(offer: offer)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlacesList() {
    if (_places.isEmpty) return _buildEmpty(S.noSavedItems);
    return RefreshIndicator(
      onRefresh: _loadPlaces,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _places.length,
        itemBuilder: (context, i) {
          final place = _places[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.teal.withAlpha(30),
                child: const Icon(Icons.place, color: Colors.teal),
              ),
              title: Text(place.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(place.address ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: place.rating != null
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, size: 16, color: Colors.amber[700]),
                        const SizedBox(width: 2),
                        Text(place.rating!.toStringAsFixed(1)),
                      ],
                    )
                  : const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DirectoryDetailPage(item: place)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bookmark_border, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(message, style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }
}
