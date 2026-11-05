import 'package:flutter/material.dart';

import '../../../../data/repositories/product_repository.dart';
import '../../../sales/models/sale_models.dart';
import '../../../sales/widgets/product_card_header.dart';
import 'nfc_theme.dart';

class ProductPickerSheet extends StatefulWidget {
  final SaleProduct? currentSelection;

  const ProductPickerSheet({super.key, this.currentSelection});

  static Future<SaleProduct?> show(
    BuildContext context, {
    SaleProduct? currentSelection,
  }) {
    return showModalBottomSheet<SaleProduct>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProductPickerSheet(currentSelection: currentSelection),
    );
  }

  @override
  State<ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<ProductPickerSheet> {
  final _searchController = TextEditingController();
  List<SaleProduct> _allProducts = [];
  List<SaleProduct> _filteredProducts = [];
  bool _loading = true;

  static const _defaultCatalogue = [
    SaleProduct(
      id: 'P000412',
      name: 'Imperial Blue Whisky',
      brand: 'Imperial Blue',
      category: 'Whisky',
      price: 680,
      size: '750 ml',
    ),
    SaleProduct(
      id: 'P000413',
      name: 'Royal Challenge Whisky',
      brand: 'Royal Challenge',
      category: 'Whisky',
      price: 820,
      size: '750 ml',
    ),
    SaleProduct(
      id: 'P000414',
      name: 'McDowells No. 1 Reserve',
      brand: 'McDowells',
      category: 'Whisky',
      price: 540,
      size: '750 ml',
    ),
    SaleProduct(
      id: 'P000415',
      name: 'Blenders Pride Rare Premium',
      brand: 'Blenders Pride',
      category: 'Whisky',
      price: 950,
      size: '750 ml',
    ),
    SaleProduct(
      id: 'P000416',
      name: 'Signature Premier Grain',
      brand: 'Signature',
      category: 'Whisky',
      price: 890,
      size: '750 ml',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchProducts() async {
    setState(() => _loading = true);
    try {
      final items = await resolveProductRepository().getProducts(limit: 50);
      if (items.isNotEmpty) {
        _allProducts = items;
      } else {
        _allProducts = _defaultCatalogue;
      }
    } catch (_) {
      _allProducts = _defaultCatalogue;
    }
    _applyFilter();
    if (mounted) setState(() => _loading = false);
  }

  void _applyFilter() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      _filteredProducts = List.of(_allProducts);
    } else {
      _filteredProducts = _allProducts.where((p) {
        final matchesName = p.name.toLowerCase().contains(query);
        final matchesId = p.id.toLowerCase().contains(query);
        final matchesBrand = p.brand.toLowerCase().contains(query);
        return matchesName || matchesId || matchesBrand;
      }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Text(
                  'Select Product',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: NfcTheme.textDark,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Search Input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(_applyFilter),
              decoration: InputDecoration(
                hintText: 'Search product by name or code...',
                hintStyle: const TextStyle(
                  color: NfcTheme.textCaption,
                  fontSize: 14,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: NfcTheme.textMuted,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(_applyFilter);
                        },
                      )
                    : null,
                filled: true,
                fillColor: NfcTheme.scaffold,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: NfcTheme.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: NfcTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: NfcTheme.primary),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: NfcTheme.borderLight),
          // List
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: NfcTheme.primary,
                    ),
                  )
                : _filteredProducts.isEmpty
                    ? const Center(
                        child: Text(
                          'No products found',
                          style: TextStyle(
                            color: NfcTheme.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: _filteredProducts.length,
                        separatorBuilder: (_, __) => const Divider(
                          height: 1,
                          indent: 68,
                          color: NfcTheme.borderLight,
                        ),
                        itemBuilder: (context, index) {
                          final item = _filteredProducts[index];
                          final isSelected =
                              widget.currentSelection?.id == item.id;
                          return ListTile(
                            onTap: () => Navigator.pop(context, item),
                            leading: Container(
                              width: 44,
                              height: 44,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: NfcTheme.beigeBox,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: item.imageUrl != null &&
                                        item.imageUrl!.isNotEmpty
                                    ? ProductThumb(
                                        imageUrl: item.imageUrl,
                                        size: 36,
                                      )
                                    : const Icon(
                                        Icons.liquor_rounded,
                                        color: NfcTheme.primary,
                                        size: 24,
                                      ),
                              ),
                            ),
                            title: Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: NfcTheme.textDark,
                              ),
                            ),
                            subtitle: Text(
                              '${item.size ?? '750 ml'} • ${item.id}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: NfcTheme.textMuted,
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(
                                    Icons.check_circle_rounded,
                                    color: NfcTheme.primary,
                                  )
                                : const Icon(
                                    Icons.chevron_right_rounded,
                                    color: NfcTheme.textCaption,
                                  ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

