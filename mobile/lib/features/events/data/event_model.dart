import '../../../core/locale/locale_provider.dart';

class EventModel {
  final String id;
  final String title;
  final String? titleVi;
  final String? description;
  final String? descriptionVi;
  final String? imageUrl;
  final DateTime startDate;
  final DateTime? endDate;
  final String? location;
  final String? locationVi;
  final String? address;
  final String? addressVi;
  final double? lat;
  final double? lng;
  final String price;
  final String? source;
  final String? sourceUrl;
  final String status;
  final String? categoryId;
  final Map<String, dynamic>? category;

  EventModel({
    required this.id,
    required this.title,
    this.titleVi,
    this.description,
    this.descriptionVi,
    this.imageUrl,
    required this.startDate,
    this.endDate,
    this.location,
    this.locationVi,
    this.address,
    this.addressVi,
    this.lat,
    this.lng,
    this.price = 'Free',
    this.source,
    this.sourceUrl,
    this.status = 'PUBLISHED',
    this.categoryId,
    this.category,
  });

  String get displayTitle => localeProvider.isVi ? (titleVi ?? title) : title;

  String get displayDescription => localeProvider.isVi ? (descriptionVi ?? description ?? '') : (description ?? '');

  String get displayLocation => localeProvider.isVi ? (locationVi ?? location ?? '') : (location ?? '');

  String get displayAddress => localeProvider.isVi ? (addressVi ?? address ?? '') : (address ?? '');

  String get categoryName {
    if (category == null) return localeProvider.isVi ? 'Chung' : 'General';
    return localeProvider.isVi
        ? (category!['nameVi'] ?? category!['name'] ?? '')
        : (category!['name'] ?? '');
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as String,
      title: json['title'] as String,
      titleVi: json['titleVi'] as String?,
      description: json['description'] as String?,
      descriptionVi: json['descriptionVi'] as String?,
      imageUrl: json['imageUrl'] as String?,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'] as String)
          : null,
      location: json['location'] as String?,
      locationVi: json['locationVi'] as String?,
      address: json['address'] as String?,
      addressVi: json['addressVi'] as String?,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      price: json['price'] as String? ?? 'Free',
      source: json['source'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      status: json['status'] as String? ?? 'PUBLISHED',
      categoryId: json['categoryId'] as String?,
      category: json['category'] as Map<String, dynamic>?,
    );
  }
}
