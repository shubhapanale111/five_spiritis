import 'package:flutter/foundation.dart';
import '../../../core/managers/date_time_manager.dart';
import '../../../core/utils/common_methods.dart';

/// Sales module data models — simulation only, no API.
class SaleProduct {
  final String id;
  final String name;
  final String brand;
  final String category;
  final int price;
  final int mrpAmount;
  final int saleAmount;
  final int incentiveAmount;
  final bool outOfStock;
  final String? size;
  final String? imageUrl;

  const SaleProduct({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    int? mrpAmount,
    int? saleAmount,
    this.incentiveAmount = 0,
    this.outOfStock = false,
    this.size,
    this.imageUrl,
  }) : mrpAmount = mrpAmount ?? price,
       saleAmount = saleAmount ?? price;

  factory SaleProduct.fromJson(Map<String, dynamic> json) {
    final mrp =
        (json['mrpAmount'] as num?)?.toInt() ??
        (json['bottlePrice'] as num?)?.toInt() ??
        (json['price'] as num?)?.toInt() ??
        0;
    final sale =
        (json['saleAmount'] as num?)?.toInt() ??
        (json['price'] as num?)?.toInt() ??
        (mrp > 0 ? mrp : 0);
    final effectivePrice = sale > 0 ? sale : mrp;
    final outOfStock =
        json['outOfStock'] == true ||
        json['outOfStock']?.toString().toLowerCase() == 'true';

    debugPrint(
      'SaleProduct.fromJson - productImageUrl: ${json['productImageUrl']}, '
      'imageUrl: ${json['imageUrl']}, photoUrl: ${json['photoUrl']}, '
      'image: ${json['image']}',
    );
    final rawImage =
        json['productImageUrl'] ??
        json['imageUrl'] ??
        json['photoUrl'] ??
        json['image'];
    final resolvedImage = rawImage is Map
        ? (rawImage['url'] ?? rawImage['fileUrl'] ?? rawImage['secure_url'])
              ?.toString()
        : rawImage?.toString();
    final finalImageUrl =
        (resolvedImage != null && resolvedImage.trim().isNotEmpty)
        ? resolvedImage.trim()
        : null;
    debugPrint(
      'SaleProduct.fromJson - rawImage type: ${rawImage.runtimeType}, '
      'resolvedImage: $resolvedImage, finalImageUrl: $finalImageUrl',
    );

    final productName = json['name'] ?? json['productName'] ?? json['_id'];
    debugPrint(
      '[SaleProduct.fromJson] Product "$productName": '
      'productImageUrl=${json['productImageUrl']}, imageUrl=${json['imageUrl']} '
      '=> resolvedImageUrl=$finalImageUrl',
    );

    return SaleProduct(
      id:
          json['_id']?.toString() ??
          json['id']?.toString() ??
          json['customId']?.toString() ??
          '',
      name: json['name']?.toString() ?? json['productName']?.toString() ?? '',
      brand: json['brandName']?.toString() ?? json['brand']?.toString() ?? '',
      category:
          json['categoryName']?.toString() ??
          json['category']?.toString() ??
          '',
      price: effectivePrice,
      mrpAmount: mrp > 0 ? mrp : effectivePrice,
      saleAmount: sale > 0 ? sale : effectivePrice,
      incentiveAmount: (json['incentiveAmount'] as num?)?.toInt() ?? 0,
      outOfStock: outOfStock,
      size: json['size']?.toString(),
      imageUrl: finalImageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'category': category,
        'price': price,
        'mrpAmount': mrpAmount,
        'saleAmount': saleAmount,
        'incentiveAmount': incentiveAmount,
        'outOfStock': outOfStock,
        'size': size,
        'imageUrl': imageUrl,
      };

  String get formattedPrice => '₹${CommonMethods.formatIndianAmount(price)}';
  String get formattedMrpAmount =>
      '₹${CommonMethods.formatIndianAmount(mrpAmount)}';
  String get formattedSaleAmount =>
      '₹${CommonMethods.formatIndianAmount(saleAmount)}';
  bool get hasDiscount =>
      mrpAmount != saleAmount && mrpAmount > 0 && saleAmount > 0;
}

class CartItem {
  final SaleProduct product;
  final int qty;

  const CartItem({required this.product, this.qty = 1});

  /// Restores a cart item persisted by [toJson].
  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        product: SaleProduct.fromJson(
          Map<String, dynamic>.from(json['product'] as Map? ?? const {}),
        ),
        qty: (json['qty'] as num?)?.toInt() ?? 1,
      );

  /// Serializable snapshot used to persist the cart across app restarts.
  Map<String, dynamic> toJson() => {'product': product.toJson(), 'qty': qty};

  int get total => product.price * qty;

  String get formattedTotal =>
      '₹${CommonMethods.formatIndianAmount(total)}';
}

enum SaleEntryType { individual, branch }

class SaleEntry {
  final String productName;
  final String category;
  final String brand;
  final String? imageUrl;
  final SaleEntryType type;
  final int saleAmount;
  final int incentive;
  final DateTime dateTime;
  final int quantity;
  final String? incentiveType;

  SaleEntry({
    required this.productName,
    required this.category,
    required this.brand,
    this.imageUrl,
    required this.type,
    required this.saleAmount,
    required this.incentive,
    required this.dateTime,
    this.quantity = 1,
    this.incentiveType,
  });

  String get formattedSaleAmount =>
      '₹${CommonMethods.formatIndianAmount(saleAmount)}';
  String get formattedIncentive =>
      '₹${CommonMethods.formatIndianAmount(incentive)}';
  String get typeLabel => type == SaleEntryType.individual ? 'Individual' : 'Branch';
  String get formattedDate => DateTimeManager.instance.formatToIstDateFromDateTime(dateTime);
  String get formattedTime => DateTimeManager.instance.formatToIstTimeFromDateTime(dateTime);
}

/// Period totals returned inside the `GET /sales/my` response `data.stats`
/// object — the separate `/sales/stats` endpoint is not used.
class SalesStats {
  final int individualSale;
  final int individualProductsSold;
  final int individualIncentive;
  final int branchSale;
  final int branchProductsSold;
  final int branchIncentive;

  const SalesStats({
    this.individualSale = 0,
    this.individualProductsSold = 0,
    this.individualIncentive = 0,
    this.branchSale = 0,
    this.branchProductsSold = 0,
    this.branchIncentive = 0,
  });

  static const SalesStats empty = SalesStats();

  factory SalesStats.fromJson(Map<String, dynamic> json) {
    int read(String key) => (json[key] as num?)?.toInt() ?? 0;
    return SalesStats(
      individualSale: read('individualSales'),
      individualProductsSold: read('individualProducts'),
      individualIncentive: read('individualIncentive'),
      branchSale: read('branchSales'),
      branchProductsSold: read('branchProducts'),
      branchIncentive: read('branchIncentive'),
    );
  }

  SalesStats copyWith({
    int? individualSale,
    int? individualProductsSold,
    int? individualIncentive,
    int? branchSale,
    int? branchProductsSold,
    int? branchIncentive,
  }) {
    return SalesStats(
      individualSale: individualSale ?? this.individualSale,
      individualProductsSold:
          individualProductsSold ?? this.individualProductsSold,
      individualIncentive: individualIncentive ?? this.individualIncentive,
      branchSale: branchSale ?? this.branchSale,
      branchProductsSold: branchProductsSold ?? this.branchProductsSold,
      branchIncentive: branchIncentive ?? this.branchIncentive,
    );
  }

  String get formattedIndividualSale =>
      '₹${CommonMethods.formatIndianAmount(individualSale)}';
  String get formattedBranchSale =>
      '₹${CommonMethods.formatIndianAmount(branchSale)}';
  String get formattedIndividualIncentive =>
      '₹${CommonMethods.formatIndianAmount(individualIncentive)}';
  String get formattedBranchIncentive =>
      '₹${CommonMethods.formatIndianAmount(branchIncentive)}';
}
