import 'sale_models.dart';

/// Mock catalog — in-memory simulation data for sales module.
/// Follows existing MockUserRepository singleton pattern.
class MockCatalog {
  static final MockCatalog instance = MockCatalog._();
  MockCatalog._();

  static final _products = <SaleProduct>[
    const SaleProduct(
      id: 'p01',
      name: 'Double Wood 12',
      brand: 'RS',
      category: 'Whisky',
      price: 7800,
    ),
    const SaleProduct(
      id: 'p02',
      name: 'Double Wood 18',
      brand: 'RS',
      category: 'Whisky',
      price: 11200,
    ),
    const SaleProduct(
      id: 'p03',
      name: 'Macallan Sherry Oak 12 YR',
      brand: 'Macallan',
      category: 'Whisky',
      price: 15400,
    ),
    const SaleProduct(
      id: 'p04',
      name: 'Double Water',
      brand: 'RS',
      category: 'Water',
      price: 150,
    ),
    const SaleProduct(
      id: 'p05',
      name: 'Double Wood 8',
      brand: 'RS',
      category: 'Whisky',
      price: 4200,
    ),
    const SaleProduct(
      id: 'p06',
      name: 'Imperial Blue',
      brand: 'RS',
      category: 'Whisky',
      price: 1100,
    ),
    const SaleProduct(
      id: 'p07',
      name: 'Blender\'s Pride',
      brand: 'RS',
      category: 'Whisky',
      price: 950,
    ),
    const SaleProduct(
      id: 'p08',
      name: 'Signature',
      brand: 'RS',
      category: 'Whisky',
      price: 2200,
    ),
  ];

  List<SaleProduct> get products => _products;

  List<SaleProduct> search(String query) {
    if (query.isEmpty) return _products;
    final q = query.toLowerCase();
    return _products
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.brand.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q))
        .toList();
  }

  SaleProduct? findById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  static const stats = SalesStats(
    individualSale: 24500,
    branchSale: 42900,
    individualProductsSold: 18,
    branchProductsSold: 83,
    individualIncentive: 1850,
    branchIncentive: 3104,
  );

  static final todaySales = [
    SaleEntry(
      productName: 'Double Wood 12 \u2022 750ml',
      category: 'Whisky',
      brand: 'RS',
      type: SaleEntryType.branch,
      saleAmount: 7800,
      incentive: 200,
      dateTime: DateTime(2026, 9, 4, 12, 30),
      quantity: 2,
    ),
    SaleEntry(
      productName: 'Double Wood 12 \u2022 750ml',
      category: 'Whisky',
      brand: 'RS',
      type: SaleEntryType.single,
      saleAmount: 7800,
      incentive: 300,
      dateTime: DateTime(2026, 9, 4, 14, 15),
      quantity: 2,
    ),
    SaleEntry(
      productName: 'Macallan Sherry Oak 12 YR',
      category: 'Whisky',
      brand: 'Macallan',
      type: SaleEntryType.single,
      saleAmount: 15400,
      incentive: 616,
      dateTime: DateTime(2026, 9, 4, 10, 0),
      quantity: 1,
    ),
  ];

  /// This week's entries (within last 7 days, not today)
  static final thisWeekSales = [
    SaleEntry(
      productName: 'Double Wood 18 \u2022 750ml',
      category: 'Whisky',
      brand: 'RS',
      type: SaleEntryType.branch,
      saleAmount: 11200,
      incentive: 448,
      dateTime: DateTime(2026, 9, 3, 11, 30),
      quantity: 1,
    ),
    SaleEntry(
      productName: 'Imperial Blue \u2022 750ml',
      category: 'Whisky',
      brand: 'RS',
      type: SaleEntryType.single,
      saleAmount: 1100,
      incentive: 44,
      dateTime: DateTime(2026, 9, 2, 15, 45),
      quantity: 3,
    ),
    SaleEntry(
      productName: 'Signature \u2022 750ml',
      category: 'Whisky',
      brand: 'RS',
      type: SaleEntryType.single,
      saleAmount: 2200,
      incentive: 88,
      dateTime: DateTime(2026, 9, 1, 9, 20),
      quantity: 2,
    ),
  ];

  /// Previous month entries (August)
  static final augustSales = [
    SaleEntry(
      productName: 'Double Wood 12 \u2022 750ml',
      category: 'Whisky',
      brand: 'RS',
      type: SaleEntryType.branch,
      saleAmount: 7800,
      incentive: 200,
      dateTime: DateTime(2026, 8, 18, 12, 30),
      quantity: 2,
    ),
    SaleEntry(
      productName: 'Blender\'s Pride \u2022 750ml',
      category: 'Whisky',
      brand: 'RS',
      type: SaleEntryType.single,
      saleAmount: 950,
      incentive: 38,
      dateTime: DateTime(2026, 8, 15, 10, 0),
      quantity: 5,
    ),
    SaleEntry(
      productName: 'Double Wood 8 \u2022 750ml',
      category: 'Whisky',
      brand: 'RS',
      type: SaleEntryType.branch,
      saleAmount: 4200,
      incentive: 168,
      dateTime: DateTime(2026, 8, 10, 14, 30),
      quantity: 1,
    ),
  ];

  /// Two months ago (July) — empty, shows NoDataWidget
  static final julySales = <SaleEntry>[];

  /// Mutable list — new entries appended on submit so tab reflects immediately.
  final List<SaleEntry> extraTodaySales = [];

  List<SaleEntry> get allTodaySales => [...todaySales, ...extraTodaySales];

  /// Returns sales entries filtered by period label.
  /// Last month (3rd month option) returns empty list for NoDataWidget.
  List<SaleEntry> salesByPeriod(String period) {
    switch (period) {
      case 'Today':
        return allTodaySales;
      case 'This Week':
        return [...todaySales, ...thisWeekSales, ...extraTodaySales];
      default:
        // Month names — check if it's August (has data) or older (empty)
        if (period == 'Aug' || period == 'August') return augustSales;
        if (period == 'Jul' || period == 'July') return julySales;
        // Any other month (June, May, etc.) — empty
        return [];
    }
  }
}
