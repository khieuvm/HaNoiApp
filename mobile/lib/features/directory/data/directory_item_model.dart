import '../../../core/locale/locale_provider.dart';

class DirectoryItemModel {
  final String id;
  final String name;
  final String? nameVi;
  final String? description;
  final String? descriptionVi;
  final String? address;
  final String? addressVi;
  final double? lat;
  final double? lng;
  final String? phone;
  final String? website;
  final String? imageUrl;
  final List<String> images;
  final Map<String, dynamic>? hours;
  final double? rating;
  final int? priceLevel;
  final String? categoryId;
  final Map<String, dynamic>? category;

  DirectoryItemModel({
    required this.id,
    required this.name,
    this.nameVi,
    this.description,
    this.descriptionVi,
    this.address,
    this.addressVi,
    this.lat,
    this.lng,
    this.phone,
    this.website,
    this.imageUrl,
    this.images = const [],
    this.hours,
    this.rating,
    this.priceLevel,
    this.categoryId,
    this.category,
  });

  factory DirectoryItemModel.fromJson(Map<String, dynamic> json) {
    return DirectoryItemModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      nameVi: json['nameVi'],
      description: json['description'],
      descriptionVi: json['descriptionVi'],
      address: json['address'],
      addressVi: json['addressVi'],
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      phone: json['phone'],
      website: json['website'],
      imageUrl: json['imageUrl'],
      images: (json['images'] as List?)?.map((e) => e.toString()).toList() ?? [],
      hours: json['hours'] is Map ? Map<String, dynamic>.from(json['hours']) : null,
      rating: (json['rating'] as num?)?.toDouble(),
      priceLevel: json['priceLevel'],
      categoryId: json['categoryId'],
      category: json['category'] is Map ? Map<String, dynamic>.from(json['category']) : null,
    );
  }

  String get displayName => localeProvider.isVi ? (nameVi ?? name) : name;

  String get displayDescription => localeProvider.isVi ? (descriptionVi ?? description ?? '') : (description ?? '');

  String get displayAddress => localeProvider.isVi ? (addressVi ?? address ?? '') : (address ?? '');

  String get categoryName {
    if (category == null) return '';
    return localeProvider.isVi
        ? (category!['nameVi'] ?? category!['name'] ?? '')
        : (category!['name'] ?? '');
  }

  String get priceLevelText {
    if (priceLevel == null) return '';
    return '₫' * priceLevel!;
  }

  bool get hasLocation => lat != null && lng != null;
}
