import '../../../core/locale/locale_provider.dart';

class OfferModel {
  final String id;
  final String title;
  final String? titleVi;
  final String? description;
  final String? descriptionVi;
  final String? imageUrl;
  final String? discount;
  final String? merchant;
  final DateTime? validFrom;
  final DateTime? validTo;
  final String? promoCode;
  final String? sourceUrl;
  final String status;
  final String? categoryId;
  final Map<String, dynamic>? category;

  OfferModel({
    required this.id,
    required this.title,
    this.titleVi,
    this.description,
    this.descriptionVi,
    this.imageUrl,
    this.discount,
    this.merchant,
    this.validFrom,
    this.validTo,
    this.promoCode,
    this.sourceUrl,
    this.status = 'PUBLISHED',
    this.categoryId,
    this.category,
  });

  String get displayTitle => localeProvider.isVi ? (titleVi ?? title) : title;

  String get displayDescription => localeProvider.isVi ? (descriptionVi ?? description ?? '') : (description ?? '');

  String get categoryName {
    if (category == null) return '';
    return localeProvider.isVi
        ? (category!['nameVi'] ?? category!['name'] ?? '')
        : (category!['name'] ?? '');
  }

  bool get isExpired =>
      validTo != null && validTo!.isBefore(DateTime.now());

  int? get daysLeft {
    if (validTo == null) return null;
    final diff = validTo!.difference(DateTime.now()).inDays;
    return diff >= 0 ? diff : null;
  }

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'] as String,
      title: json['title'] as String,
      titleVi: json['titleVi'] as String?,
      description: json['description'] as String?,
      descriptionVi: json['descriptionVi'] as String?,
      imageUrl: json['imageUrl'] as String?,
      discount: json['discount'] as String?,
      merchant: json['merchant'] as String?,
      validFrom: json['validFrom'] != null
          ? DateTime.parse(json['validFrom'] as String)
          : null,
      validTo: json['validTo'] != null
          ? DateTime.parse(json['validTo'] as String)
          : null,
      promoCode: json['promoCode'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      status: json['status'] as String? ?? 'PUBLISHED',
      categoryId: json['categoryId'] as String?,
      category: json['category'] as Map<String, dynamic>?,
    );
  }
}
