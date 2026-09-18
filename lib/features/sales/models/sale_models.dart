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
    final rawIncentive =
        json['incentiveAmount'] ??
        json['incentive'] ??
        (json['incentiveDetails'] is Map
            ? (json['incentiveDetails'] as Map)['amount']
            : 0) ??
        0;
    final incentive = rawIncentive is num
        ? rawIncentive.toInt()
        : int.tryParse(rawIncentive.toString()) ?? 0;
    final outOfStock =
        json['outOfStock'] == true ||
        json['outOfStock']?.toString().toLowerCase() == 'true';

    final rawImage =
        json['productImageUrl'] ??
        json['imageUrl'] ??
        json['photoUrl'] ??
        json['image'] ??
        json['productImage'] ??
        json['thumbnail'];
    final image = rawImage is Map
        ? rawImage['url']?.toString() ??
              rawImage['fileUrl']?.toString() ??
              rawImage['secure_url']?.toString()
        : rawImage?.toString();
    final images = json['images'];
    final imageFromList = images is List && images.isNotEmpty
        ? (images.first is Map
              ? (images.first['url'] ??
                        images.first['fileUrl'] ??
                        images.first['secure_url'])
                    ?.toString()
              : images.first?.toString())
        : null;

    return SaleProduct(
      id:
          json['_id']?.toString() ??
          json['id']?.toString() ??
          json['customId']?.toString() ??
          '',
      name: json['name']?.toString() ?? '',
      brand: json['brandName']?.toString() ?? json['brand']?.toString() ?? '',
      category:
          json['categoryName']?.toString() ??
          json['category']?.toString() ??
          '',
      price: effectivePrice,
      mrpAmount: mrp > 0 ? mrp : effectivePrice,
      saleAmount: sale > 0 ? sale : effectivePrice,
      incentiveAmount: incentive,
      outOfStock: outOfStock,
      size: json['size']?.toString(),
      imageUrl: image ?? imageFromList,
    );
  }

  String get formattedPrice => '₹$price';
  String get formattedMrpAmount => '₹$mrpAmount';
  String get formattedSaleAmount => '₹$saleAmount';
  bool get hasDiscount =>
      mrpAmount != saleAmount && mrpAmount > 0 && saleAmount > 0;
}

class CartItem {
  final SaleProduct product;
  final int qty;

  const CartItem({required this.product, this.qty = 1});

  int get total => product.price * qty;

  String get formattedTotal => '₹$total';
}

enum SaleEntryType { single, branch }

class SaleEntry {
  final String productName;
  final String category;
  final String brand;
  final SaleEntryType type;
  final int saleAmount;
  final int incentive;
  final DateTime dateTime;
  final int quantity;

  SaleEntry({
    required this.productName,
    required this.category,
    required this.brand,
    required this.type,
    required this.saleAmount,
    required this.incentive,
    required this.dateTime,
    this.quantity = 1,
  });

  String get formattedSaleAmount => '₹$saleAmount';
  String get formattedIncentive => '₹$incentive';
  String get typeLabel => type == SaleEntryType.single ? 'Single' : 'Branch';
  String get formattedDate => '${dateTime.day} Aug ${dateTime.year}';
  String get formattedTime {
    final h = dateTime.hour > 12
        ? dateTime.hour - 12
        : (dateTime.hour == 0 ? 12 : dateTime.hour);
    final m = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }
}

class SalesStats {
  final int individualSale;
  final int branchSale;
  final int individualProductsSold;
  final int branchProductsSold;
  final int individualIncentive;
  final int branchIncentive;

  const SalesStats({
    required this.individualSale,
    required this.branchSale,
    required this.individualProductsSold,
    required this.branchProductsSold,
    required this.individualIncentive,
    required this.branchIncentive,
  });

  String get formattedIndividualSale => '₹$individualSale';
  String get formattedBranchSale => '₹$branchSale';
  String get formattedIndividualIncentive => '₹$individualIncentive';
  String get formattedBranchIncentive => '₹$branchIncentive';
}
