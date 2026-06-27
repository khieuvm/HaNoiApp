import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/locale/app_localizations.dart';
import '../../data/offer_model.dart';
import 'offer_detail_page.dart';
import '../../../../shared/widgets/shimmer_loading.dart';
import '../../../../shared/widgets/error_view.dart';

class OffersPage extends StatefulWidget {
  const OffersPage({super.key});

  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> {
  List<OfferModel> _offers = [];
  bool _loading = true;
  bool _hasError = false;
  int _page = 1;
  int _totalPages = 1;
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _loadOffers();
  }

  Future<void> _loadOffers({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      if (mounted) setState(() => _loading = true);
    }
    try {
      final res = await ApiClient.instance.get('/offers', queryParameters: {
        'page': _page.toString(),
        'limit': '20',
      });
      final list = ((res.data['data'] as List?) ?? [])
          .map((e) => OfferModel.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) {
        setState(() {
          if (refresh || _page == 1) {
            _offers = list;
          } else {
            _offers.addAll(list);
          }
          _totalPages = res.data['totalPages'] ?? 1;
          _loading = false;
          _loadingMore = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _loading = false; _loadingMore = false; if (_page == 1) _hasError = true; });
    }
  }

  void _loadMore() {
    if (_loadingMore || _page >= _totalPages) return;
    _page++;
    _loadingMore = true;
    _loadOffers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.offers)),
      body: _loading
          ? const ShimmerList(itemHeight: 110)
          : _hasError
              ? ErrorView(
                  message: S.loadError,
                  icon: Icons.cloud_off,
                  onRetry: () {
                    setState(() { _hasError = false; });
                    _loadOffers(refresh: true);
                  },
                )
              : _offers.isEmpty
                  ? ErrorView.empty(message: S.noResults, icon: Icons.local_offer_outlined)
              : RefreshIndicator(
                  onRefresh: () => _loadOffers(refresh: true),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (scroll) {
                      if (scroll.metrics.pixels >=
                          scroll.metrics.maxScrollExtent - 200) {
                        _loadMore();
                      }
                      return false;
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _offers.length + (_loadingMore ? 1 : 0),
                      itemBuilder: (context, i) {
                        if (i >= _offers.length) {
                          return const Center(
                              child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          ));
                        }
                        return _OfferCard(
                          offer: _offers[i],
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  OfferDetailPage(offer: _offers[i]),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final OfferModel offer;
  final VoidCallback onTap;
  const _OfferCard({required this.offer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final daysLeft = offer.daysLeft;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            // Discount badge
            Container(
              width: 72,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.deepOrange, Colors.orange.shade400],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(offer.discount ?? 'SALE',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ],
              ),
            ),
            // Offer info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(offer.displayTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    const SizedBox(height: 4),
                    if (offer.merchant != null)
                      Row(
                        children: [
                          Icon(Icons.store, size: 14, color: Colors.grey[500]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(offer.merchant!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                          ),
                        ],
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (offer.promoCode != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.deepOrange),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(offer.promoCode!,
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.deepOrange,
                                    letterSpacing: 1)),
                          ),
                        const Spacer(),
                        if (daysLeft != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: daysLeft <= 7
                                  ? Colors.red.shade50
                                  : Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              S.daysLeft(daysLeft),
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      daysLeft <= 7 ? Colors.red : Colors.green),
                            ),
                          ),
                        if (offer.validTo != null && daysLeft == null)
                          Text(S.expired,
                              style: TextStyle(
                                  fontSize: 11, color: Colors.grey[500])),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
