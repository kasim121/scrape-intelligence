import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.name,
    required this.url,
    this.priceValue,
    this.currency,
    this.symbol,
    this.description,
    this.imageUrl,
    this.rating,
  });

  final String name;
  final String url;
  final double? priceValue;
  final String? currency;
  final String? symbol;
  final String? description;
  final String? imageUrl;
  final double? rating;

  String get priceLabel {
    if (priceValue == null) return '—';
    final mark = symbol ?? '';
    final code = currency ?? '';
    return '$mark${priceValue!.toStringAsFixed(2)} $code'.trim();
  }

  String get displayPrice {
    if (priceValue == null) return '—';
    final amount = priceValue!.toStringAsFixed(2);
    if (symbol != null && symbol!.isNotEmpty) return '$symbol$amount';
    if (currency != null && currency!.isNotEmpty) return '$amount $currency';
    return amount;
  }

  bool get isHealed =>
      (description?.isNotEmpty ?? false) &&
      (imageUrl?.isNotEmpty ?? false) &&
      rating != null;

  factory Product.fromJson(Map<String, dynamic> json) {
    final priceMap = _asMap(json['price']);
    final inputMap = _asMap(json['input']);

    return Product(
      name: (json['product_name'] as String?)?.trim().isNotEmpty == true
          ? json['product_name'] as String
          : 'Unknown product',
      url: inputMap?['url'] as String? ?? json['url'] as String? ?? '',
      priceValue: _toDouble(priceMap?['value'] ?? json['price']),
      currency: priceMap?['currency'] as String?,
      symbol: priceMap?['symbol'] as String?,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      rating: _toDouble(json['rating']),
    );
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static double? _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  @override
  List<Object?> get props => [
        name,
        url,
        priceValue,
        currency,
        symbol,
        description,
        imageUrl,
        rating,
      ];
}
