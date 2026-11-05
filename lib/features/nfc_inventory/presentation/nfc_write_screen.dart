import 'package:flutter/material.dart';

import '../../../core/utils/toast_helper.dart';
import '../../sales/models/sale_models.dart';
import '../../sales/widgets/product_card_header.dart';
import '../domain/nfc_case_record.dart';
import '../domain/product_card_codec.dart';
import '../services/ndef_product_card_service.dart';
import 'nfc_case_details_screen.dart';
import 'widgets/nfc_illustrations.dart';
import 'widgets/nfc_stepper.dart';
import 'widgets/nfc_theme.dart';
import 'widgets/product_picker_sheet.dart';

class NfcWriteScreen extends StatefulWidget {
  final String? initialCaseName;
  final SaleProduct? initialProduct;
  final int? initialQuantity;

  const NfcWriteScreen({
    super.key,
    this.initialCaseName,
    this.initialProduct,
    this.initialQuantity,
  });

  @override
  State<NfcWriteScreen> createState() => _NfcWriteScreenState();
}

class _NfcWriteScreenState extends State<NfcWriteScreen> {
  final _service = NfcProductCardService();
  late final TextEditingController _caseNameController;
  late SaleProduct? _selectedProduct;
  late int _quantity;

  int _currentStep = 1;
  bool _isWriting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _caseNameController = TextEditingController(
      text: widget.initialCaseName ?? 'Whisky Case 01',
    );
    _selectedProduct = widget.initialProduct ??
        const SaleProduct(
          id: 'P000412',
          name: 'Imperial Blue Whisky',
          brand: 'Imperial Blue',
          category: 'Whisky',
          price: 680,
          size: '750 ml',
        );
    _quantity = widget.initialQuantity ?? 10;
  }

  @override
  void dispose() {
    _caseNameController.dispose();
    super.dispose();
  }

  void _onContinue() {
    final caseName = _caseNameController.text.trim();
    if (caseName.isEmpty) {
      ToastHelper.show(context, 'Please enter a case name.', isError: true);
      return;
    }
    if (_selectedProduct == null) {
      ToastHelper.show(context, 'Please select a product.', isError: true);
      return;
    }

    setState(() {
      _currentStep = 2;
      _errorMessage = null;
    });

    _startWriteSession();
  }

  Future<void> _startWriteSession() async {
    final caseName = _caseNameController.text.trim();
    final product = _selectedProduct!;
    final card = NfcProductCard(
      caseId: caseName,
      items: [
        ProductCardItem(productId: product.id, quantity: _quantity),
      ],
    );

    setState(() {
      _isWriting = true;
      _errorMessage = null;
    });

    try {
      await _service.write(card);

      final record = NfcCaseRecord(
        caseId: caseName,
        productId: product.id,
        productName: product.name,
        productSize: product.size,
        productCode: product.id,
        imageUrl: product.imageUrl,
        quantity: _quantity,
        updatedAt: DateTime.now(),
      );

      await NfcCaseStorage.save(record);

      if (!mounted) return;
      ToastHelper.show(context, 'Card written successfully!');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => NfcCaseDetailsScreen(
            caseRecord: record,
            isRecentlyScanned: true,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e is NfcTagFailure
          ? e.message
          : 'Could not write to tag. Hold tag still and try again.';
      setState(() => _errorMessage = msg);
      ToastHelper.show(context, msg, isError: true);
    } finally {
      if (mounted) setState(() => _isWriting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NfcTheme.scaffold,
      appBar: AppBar(
        backgroundColor: NfcTheme.scaffold,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: NfcTheme.textDark),
          onPressed: () {
            if (_currentStep == 2 && !_isWriting) {
              setState(() => _currentStep = 1);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: const Text(
          'Write to Card',
          style: TextStyle(
            color: NfcTheme.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Stepper (Step 1 Details, Step 2 Scan & Write)
            NfcStepper(currentStep: _currentStep),
            const SizedBox(height: 8),

            // Content based on step
            Expanded(
              child: _currentStep == 1
                  ? _buildStep1Details()
                  : _buildStep2ScanAndWrite(),
            ),
          ],
        ),
      ),
    );
  }

  // ---- Step 1: Form Details ---------------------------------------------
  Widget _buildStep1Details() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: NfcTheme.cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Case Name Label
              _buildRequiredLabel('Case Name'),
              const SizedBox(height: 8),
              // Case Name TextField
              TextField(
                controller: _caseNameController,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: NfcTheme.textDark,
                ),
                decoration: InputDecoration(
                  hintText: 'e.g. Whisky Case 01',
                  hintStyle: const TextStyle(
                    color: NfcTheme.textCaption,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.inventory_2_outlined,
                    color: NfcTheme.primary,
                    size: 20,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  filled: true,
                  fillColor: Colors.white,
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
                    borderSide:
                        const BorderSide(color: NfcTheme.primary, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 2. Product Label
              _buildRequiredLabel('Product'),
              const SizedBox(height: 8),
              // Product Selector
              InkWell(
                onTap: () async {
                  final picked = await ProductPickerSheet.show(
                    context,
                    currentSelection: _selectedProduct,
                  );
                  if (picked != null) {
                    setState(() => _selectedProduct = picked);
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: NfcTheme.border),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: NfcTheme.beigeBox,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: _selectedProduct?.imageUrl != null &&
                                  _selectedProduct!.imageUrl!.isNotEmpty
                              ? ProductThumb(
                                  imageUrl: _selectedProduct!.imageUrl,
                                  size: 36,
                                )
                              : const Icon(
                                  Icons.liquor_rounded,
                                  color: NfcTheme.primary,
                                  size: 24,
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedProduct?.name ?? 'Select Product',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: NfcTheme.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_selectedProduct?.size ?? '750 ml'} • ${_selectedProduct?.id ?? 'Select'}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: NfcTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: NfcTheme.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 3. Quantity Label
              _buildRequiredLabel('Quantity'),
              const SizedBox(height: 8),
              // Stepper Counter
              Container(
                width: 140,
                height: 44,
                decoration: BoxDecoration(
                  color: NfcTheme.stepperBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 18),
                      color: NfcTheme.textDark,
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                    ),
                    Text(
                      '$_quantity',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: NfcTheme.textDark,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 18),
                      color: NfcTheme.textDark,
                      onPressed: () => setState(() => _quantity++),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),

        // Continue Button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            onPressed: _onContinue,
            style: FilledButton.styleFrom(
              backgroundColor: NfcTheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Continue',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---- Step 2: Scan & Write ---------------------------------------------
  Widget _buildStep2ScanAndWrite() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // Center Hero Card
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: NfcTheme.cardDecoration(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  NfcTapIllustration(
                    height: 140,
                    showNfcText: false,
                    isScanning: _isWriting,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Tap NFC Card',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: NfcTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Place the NFC sticker behind your phone\nto write the product details.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: NfcTheme.textMuted,
                      height: 1.4,
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: NfcTheme.dangerLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: NfcTheme.dangerBorder),
                      ),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: NfcTheme.danger,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Bottom Action Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: _isWriting ? null : _startWriteSession,
              style: FilledButton.styleFrom(
                backgroundColor: NfcTheme.primary,
                disabledBackgroundColor:
                    const Color(0xFF915C38).withValues(alpha: 0.75),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isWriting) ...[
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Writing to Card...',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ] else ...[
                    const Icon(
                      Icons.nfc_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Tap to Write Again',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildRequiredLabel(String text) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: NfcTheme.textDark,
          ),
        ),
        const SizedBox(width: 3),
        const Text(
          '*',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: NfcTheme.danger,
          ),
        ),
      ],
    );
  }
}

