import 'dart:convert';

class VoucherModel {
  final String id;
  final String code;
  final String title;
  final String discountText;
  final double minSpend;
  final String expiryDate;
  final String category; // Freeship, Voucher Live, Giảm sâu, Mã Shop
  final bool isHot;
  final String affiliateUrl;

  VoucherModel({
    required this.id,
    required this.code,
    required this.title,
    required this.discountText,
    required this.minSpend,
    required this.expiryDate,
    required this.category,
    required this.isHot,
    required this.affiliateUrl,
  });

  factory VoucherModel.fromJson(Map<String, dynamic> json) {
    return VoucherModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      discountText: json['discountText']?.toString() ?? '',
      minSpend: (json['minSpend'] as num?)?.toDouble() ?? 0.0,
      expiryDate: json['expiryDate']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Mã Shop',
      isHot: json['isHot'] == true || json['isHot'] == 'true',
      affiliateUrl: json['affiliateUrl']?.toString() ?? 'https://tiktok.com',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'title': title,
      'discountText': discountText,
      'minSpend': minSpend,
      'expiryDate': expiryDate,
      'category': category,
      'isHot': isHot,
      'affiliateUrl': affiliateUrl,
    };
  }

  VoucherModel copyWith({
    String? id,
    String? code,
    String? title,
    String? discountText,
    double? minSpend,
    String? expiryDate,
    String? category,
    bool? isHot,
    String? affiliateUrl,
  }) {
    return VoucherModel(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      discountText: discountText ?? this.discountText,
      minSpend: minSpend ?? this.minSpend,
      expiryDate: expiryDate ?? this.expiryDate,
      category: category ?? this.category,
      isHot: isHot ?? this.isHot,
      affiliateUrl: affiliateUrl ?? this.affiliateUrl,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VoucherModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'VoucherModel(id: $id, code: $code, title: $title, category: $category)';
  }
}
