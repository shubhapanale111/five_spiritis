import 'package:flutter/material.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/utils/toast_helper.dart';
import '../domain/nfc_case_record.dart';
import '../services/ndef_product_card_service.dart';
import 'nfc_management_screen.dart';
import 'widgets/nfc_illustrations.dart';
import 'widgets/nfc_theme.dart';

class NfcEraseScreen extends StatefulWidget {
  final NfcCaseRecord? caseRecord;

  const NfcEraseScreen({super.key, this.caseRecord});

  @override
  State<NfcEraseScreen> createState() => _NfcEraseScreenState();
}

class _NfcEraseScreenState extends State<NfcEraseScreen> {
  final _service = NfcProductCardService();
  bool _busy = false;
  String? _status;

  Future<void> _eraseCard() async {
    setState(() {
      _busy = true;
      _status = 'Hold the card near the back of your phone to erase...';
    });

    try {
      await _service.erase();
      if (widget.caseRecord != null) {
        await NfcCaseStorage.remove(widget.caseRecord!.caseId);
      }
      if (!mounted) return;
      ToastHelper.show(context, 'Card erased successfully.');
      // Navigate back to NFC Inventory hub; pop the stack up to it if it
      // already exists, otherwise push it as a replacement.
      bool poppedToNfc = false;
      Navigator.of(context).popUntil((route) {
        if (route.settings.name == AppRoutes.nfcManagement) {
          poppedToNfc = true;
          return true;
        }
        return route.isFirst;
      });
      if (!poppedToNfc) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            settings: const RouteSettings(name: AppRoutes.nfcManagement),
            builder: (_) => const NfcManagementScreen(),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = e is NfcTagFailure
            ? e.message
            : 'Hold the tag to your phone to erase, or check NFC settings.';
      });
      ToastHelper.show(context, _status!, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final record = widget.caseRecord;
    final caseTitle = record != null
        ? '${record.caseId} • ${record.quantity} Units'
        : 'All Case & Product Data';

    return Scaffold(
      backgroundColor: NfcTheme.scaffold,
      appBar: AppBar(
        backgroundColor: NfcTheme.scaffold,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: NfcTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Erase Card',
          style: TextStyle(
            color: NfcTheme.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              const Spacer(),
              // Central Icon
              const Center(
                child: NfcEraseIllustration(size: 80),
              ),
              const SizedBox(height: 24),
              // Title
              const Text(
                'Erase NFC Card?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: NfcTheme.textDark,
                ),
              ),
              const SizedBox(height: 8),
              // Subtitle
              const Text(
                'This will clear all data from the card\nand make it empty.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: NfcTheme.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              // Current Data Card
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF1EC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF3DAD2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.inventory_2_outlined,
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
                            'Current Data (will be removed)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9E6554),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            caseTitle,
                            style: const TextStyle(
                              fontSize: 14.5,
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
              const Spacer(flex: 2),

              // Bottom Actions
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _eraseCard,
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                        ),
                  label: Text(
                    _busy ? 'Hold Card Near Device...' : 'Erase Card',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: NfcTheme.danger,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: TextButton(
                  onPressed: _busy ? null : () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: NfcTheme.textMuted,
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

