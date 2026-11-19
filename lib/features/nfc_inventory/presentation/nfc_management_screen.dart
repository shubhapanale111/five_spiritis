import 'package:flutter/material.dart';

import '../../../core/constants/app_routes.dart';
import 'nfc_erase_screen.dart';
import 'nfc_read_screen.dart';
import 'nfc_write_screen.dart';
import 'widgets/nfc_illustrations.dart';
import 'widgets/nfc_theme.dart';

/// The main hub screen for NFC Inventory Management.
class NfcManagementScreen extends StatelessWidget {
  const NfcManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void returnToDashboard() {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.dashboard, (_) => false);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) returnToDashboard();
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
            onPressed: returnToDashboard,
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'NFC Inventory',
                style: TextStyle(
                  color: NfcTheme.textDark,
                  fontSize: 18.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 1),
              Text(
                'Manage product cases with NFC',
                style: TextStyle(
                  color: NfcTheme.textMuted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          centerTitle: false,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              // Hero Illustration Banner
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7EFE7).withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: NfcTapIllustration(height: 135, showNfcText: true),
                ),
              ),
              const SizedBox(height: 16),

              // 1. Write to Card
              _ActionOptionCard(
                icon: Icons.edit_outlined,
                title: 'Write to Card',
                subtitle: 'Add product, case name & quantity',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NfcWriteScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),

              // 2. Read Card
              _ActionOptionCard(
                icon: Icons.crop_free_rounded,
                title: 'Read Card',
                subtitle: 'View product details from NFC',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NfcReadScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),

              // 3. Erase Card
              _ActionOptionCard(
                icon: Icons.delete_outline_rounded,
                title: 'Erase Card',
                subtitle: 'Clear data from NFC card',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NfcEraseScreen()),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Bottom Info Banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: NfcTheme.beigeBox,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NfcTheme.border),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: NfcTheme.primary,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Use NFC to tag a product case for quick identification and inventory management.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: NfcTheme.textMuted,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
              child: Center(
                child: Icon(icon, color: NfcTheme.primary, size: 22),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: NfcTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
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
  }
}
