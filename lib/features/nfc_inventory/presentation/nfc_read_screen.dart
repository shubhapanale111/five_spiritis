import 'dart:async';
import 'package:flutter/material.dart';

import '../../../../data/repositories/product_repository.dart';
import '../../sales/widgets/product_card_header.dart';
import '../domain/nfc_case_record.dart';
import '../services/ndef_product_card_service.dart';
import '../services/nfc_auto_launcher.dart';
import 'nfc_case_details_screen.dart';
import 'widgets/nfc_illustrations.dart';
import 'widgets/nfc_theme.dart';

class NfcReadScreen extends StatefulWidget {
  const NfcReadScreen({super.key});

  @override
  State<NfcReadScreen> createState() => _NfcReadScreenState();
}

class _NfcReadScreenState extends State<NfcReadScreen> {
  final _service = NfcProductCardService();
  final _searchController = TextEditingController();
  StreamSubscription<NfcCaseRecord>? _tagSubscription;

  int _selectedTab = 0; // 0 = Scan Card, 1 = Search Case
  bool _isScanning = false;
  bool _isNavigating = false;
  String? _errorMessage;

  List<NfcCaseRecord> _savedCases = [];
  List<NfcCaseRecord> _filteredCases = [];

  @override
  void initState() {
    super.initState();
    // Tell NfcAutoLauncher not to fire global nav pushes while this screen is
    // active — we handle navigation ourselves via _navigateToDetails.
    NfcAutoLauncher.suppressGlobalNavigation = true;
    _loadSavedCases();
    // Listen to foreground-dispatch tags via NfcAutoLauncher native channel.
    // Using a single _navigateToDetails guard prevents duplicate navigations
    // when both paths fire for the same tag tap.
    _tagSubscription =
        NfcAutoLauncher.onTagScanned.listen(_navigateToDetails);
    _startScanSession();
  }

  @override
  void dispose() {
    // Re-enable global navigation now that this screen is leaving.
    NfcAutoLauncher.suppressGlobalNavigation = false;
    _tagSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // ── data ──────────────────────────────────────────────────────────────────

  void _loadSavedCases() {
    final list = NfcCaseStorage.getAll();
    setState(() {
      _savedCases = list;
      _filteredCases = list;
    });
  }

  void _onSearchChanged(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filteredCases = List.of(_savedCases);
      } else {
        _filteredCases = _savedCases.where((c) {
          return c.caseId.toLowerCase().contains(q) ||
              c.productName.toLowerCase().contains(q) ||
              c.productId.toLowerCase().contains(q);
        }).toList();
      }
    });
  }

  // ── single navigation entry-point (guards against double-push) ───────────

  void _navigateToDetails(NfcCaseRecord record) {
    if (!mounted || _isNavigating) return;
    _isNavigating = true;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => NfcCaseDetailsScreen(
          caseRecord: record,
          isRecentlyScanned: true,
        ),
      ),
    );
  }

  // ── nfc_manager scan session ──────────────────────────────────────────────

  Future<void> _startScanSession() async {
    if (_isScanning || _isNavigating) return;
    setState(() {
      _isScanning = true;
      _errorMessage = null;
    });

    while (mounted && _selectedTab == 0 && !_isNavigating) {
      try {
        final tag = await _service.inspect();
        if (!mounted || _isNavigating) break;

        final card = tag.card;
        if (card != null) {
          String productName = card.items.isNotEmpty
              ? card.items.first.productId
              : 'Unknown';
          String? productSize;
          String? imageUrl;
          final productId =
              card.items.isNotEmpty ? card.items.first.productId : '';
          final quantity =
              card.items.isNotEmpty ? card.items.first.quantity : 1;

          try {
            final prod =
                await resolveProductRepository().getProductById(productId);
            if (prod != null) {
              productName = prod.name;
              productSize = prod.size;
              imageUrl = prod.imageUrl;
            }
          } catch (_) {}

          final record = NfcCaseRecord(
            caseId: card.caseId,
            productId: productId,
            productName: productName,
            productSize: productSize,
            productCode: productId,
            imageUrl: imageUrl,
            quantity: quantity,
            updatedAt: DateTime.now(),
          );
          await NfcCaseStorage.save(record);
          _navigateToDetails(record);
          break;
        } else {
          setState(() {
            _errorMessage = tag.unreadableReason ??
                'Tag scanned, but no case was found on it.';
          });
          await Future.delayed(const Duration(milliseconds: 1500));
        }
      } catch (e) {
        if (!mounted || _selectedTab != 0 || _isNavigating) break;
        // Timeout = keep looping silently.
        if (e is NfcTagFailure && e.message.contains('No tag was found')) {
          continue;
        }
        setState(() {
          _errorMessage = e is NfcTagFailure
              ? e.message
              : 'Could not read card. Ensure NFC is enabled and tap card.';
        });
        await Future.delayed(const Duration(milliseconds: 1000));
      }
    }

    if (mounted) setState(() => _isScanning = false);
  }

  // ── build ─────────────────────────────────────────────────────────────────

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
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Read Card',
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
            const SizedBox(height: 8),
            _buildSegmentedTabs(),
            const SizedBox(height: 12),
            Expanded(
              child: _selectedTab == 0
                  ? _buildScanCardView()
                  : _buildSearchCaseView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF0E5D8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (_selectedTab != 0) {
                  setState(() => _selectedTab = 0);
                  _startScanSession();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _selectedTab == 0
                      ? NfcTheme.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.crop_free_rounded,
                      size: 18,
                      color: _selectedTab == 0
                          ? Colors.white
                          : NfcTheme.primaryDark,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Scan Card',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: _selectedTab == 0
                            ? Colors.white
                            : NfcTheme.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (_selectedTab != 1) {
                  setState(() => _selectedTab = 1);
                  _loadSavedCases();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _selectedTab == 1
                      ? NfcTheme.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: _selectedTab == 1
                          ? Colors.white
                          : NfcTheme.primaryDark,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Search Case',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: _selectedTab == 1
                            ? Colors.white
                            : NfcTheme.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Scan Card tab ─────────────────────────────────────────────────────────

  Widget _buildScanCardView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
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
                    showNfcText: true,
                    isScanning: _isScanning,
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
                    'Scan the card to view its details.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: NfcTheme.textMuted,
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
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: NfcTheme.beigeBox,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: NfcTheme.border),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: NfcTheme.primary,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Hold the NFC card near the back of your phone.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: NfcTheme.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // ── Search Case tab ───────────────────────────────────────────────────────

  Widget _buildSearchCaseView() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search case name, ID or product...',
              hintStyle: const TextStyle(
                color: NfcTheme.textCaption,
                fontSize: 13.5,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: NfcTheme.textMuted,
                size: 20,
              ),
              filled: true,
              fillColor: Colors.white,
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
                borderSide:
                    const BorderSide(color: NfcTheme.primary, width: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _filteredCases.isEmpty
              ? const Center(
                  child: Text(
                    'No case records found',
                    style: TextStyle(
                      color: NfcTheme.textMuted,
                      fontSize: 14,
                    ),
                  ),
                )
              : ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _filteredCases.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = _filteredCases[index];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NfcCaseDetailsScreen(
                              caseRecord: item,
                              isRecentlyScanned: false,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: NfcTheme.cardDecoration(radius: 14),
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
                                child: item.imageUrl != null &&
                                        item.imageUrl!.isNotEmpty
                                    ? ProductThumb(
                                        imageUrl: item.imageUrl,
                                        size: 36,
                                      )
                                    : const Icon(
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
                                  Text(
                                    item.caseId,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: NfcTheme.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.productName} • ${item.quantity} Units',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: NfcTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: NfcTheme.textCaption,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
