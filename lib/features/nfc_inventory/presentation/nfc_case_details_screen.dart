import 'package:flutter/material.dart';

import '../../../core/constants/app_routes.dart';
import '../../sales/models/sale_models.dart';
import '../../sales/widgets/product_card_header.dart';
import '../domain/nfc_case_record.dart';
import 'nfc_erase_screen.dart';
import 'nfc_write_screen.dart';
import 'widgets/nfc_theme.dart';

class NfcCaseDetailsScreen extends StatelessWidget {
  final NfcCaseRecord caseRecord;
  final bool isRecentlyScanned;

  const NfcCaseDetailsScreen({
    super.key,
    required this.caseRecord,
    this.isRecentlyScanned = true,
  });

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = dt.day.toString().padLeft(2, '0');
    final month = months[dt.month - 1];
    final year = dt.year;
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final hourStr = hour12.toString().padLeft(2, '0');
    final minuteStr = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$day $month $year, $hourStr:$minuteStr $period';
  }

  void _handleBack(BuildContext context) {
    if (!isRecentlyScanned) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.nfcManagement, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = _formatDate(caseRecord.updatedAt);

    return PopScope(
      canPop: !isRecentlyScanned,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: NfcTheme.scaffold,
        appBar: AppBar(
          backgroundColor: NfcTheme.scaffold,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: NfcTheme.textDark,
            ),
            onPressed: () => _handleBack(context),
          ),
          title: const Text(
            'Case Details',
            style: TextStyle(
              color: NfcTheme.textDark,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          centerTitle: false,
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            // 1. Header Card (Case Name + Scanned badge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: NfcTheme.cardDecoration(),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: NfcTheme.beigeBox,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.inventory_2_outlined,
                        color: NfcTheme.primary,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      caseRecord.caseId,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: NfcTheme.textDark,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: NfcTheme.successLight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          color: NfcTheme.success,
                          size: 14,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Scanned',
                          style: TextStyle(
                            color: NfcTheme.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 2. Product Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: NfcTheme.cardDecoration(),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: NfcTheme.beigeBox,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child:
                          caseRecord.imageUrl != null &&
                              caseRecord.imageUrl!.isNotEmpty
                          ? ProductThumb(
                              imageUrl: caseRecord.imageUrl,
                              size: 40,
                            )
                          : const Icon(
                              Icons.liquor_rounded,
                              color: NfcTheme.primary,
                              size: 26,
                            ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          caseRecord.productName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: NfcTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${caseRecord.productSize ?? '750 ml'} • ${caseRecord.productCode ?? caseRecord.productId}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: NfcTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 3. Quantity Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: NfcTheme.cardDecoration(),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: NfcTheme.beigeBox,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.all_inbox_rounded,
                        color: NfcTheme.primary,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Quantity',
                          style: TextStyle(
                            fontSize: 12,
                            color: NfcTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${caseRecord.quantity} Units',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: NfcTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 4. Last Updated Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: NfcTheme.cardDecoration(),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: NfcTheme.beigeBox,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.calendar_today_outlined,
                        color: NfcTheme.primary,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Last Updated',
                          style: TextStyle(
                            fontSize: 12,
                            color: NfcTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formattedDate,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: NfcTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 0, 16, 18),
          child: Row(
            children: [
              // Button 1: Write Again
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final product = SaleProduct(
                        id: caseRecord.productId,
                        name: caseRecord.productName,
                        brand: 'Whisky',
                        category: 'Whisky',
                        price: 0,
                        size: caseRecord.productSize,
                        imageUrl: caseRecord.imageUrl,
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NfcWriteScreen(
                            initialCaseName: caseRecord.caseId,
                            initialProduct: product,
                            initialQuantity: caseRecord.quantity,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: NfcTheme.primary,
                      size: 18,
                    ),
                    label: const Text(
                      'Write Again',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: NfcTheme.primary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: NfcTheme.primary,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Button 2: Erase Card
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              NfcEraseScreen(caseRecord: caseRecord),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: NfcTheme.danger,
                      size: 18,
                    ),
                    label: const Text(
                      'Erase Card',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: NfcTheme.danger,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: Color(0xFFF09F98),
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
