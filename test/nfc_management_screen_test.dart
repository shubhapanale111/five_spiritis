import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:five_spirits/core/constants/app_routes.dart';
import 'package:five_spirits/features/nfc_inventory/domain/nfc_case_record.dart';
import 'package:five_spirits/features/nfc_inventory/presentation/nfc_case_details_screen.dart';
import 'package:five_spirits/features/nfc_inventory/presentation/nfc_erase_screen.dart';
import 'package:five_spirits/features/nfc_inventory/presentation/nfc_management_screen.dart';
import 'package:five_spirits/features/nfc_inventory/presentation/nfc_read_screen.dart';
import 'package:five_spirits/features/nfc_inventory/presentation/nfc_write_screen.dart';

void main() {
  group('NFC Inventory Screens UI Tests', () {
    testWidgets('NfcManagementScreen displays hub items and info banner', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: NfcManagementScreen()));
      await tester.pumpAndSettle();

      expect(find.text('NFC Inventory'), findsOneWidget);
      expect(find.text('Manage product cases with NFC'), findsOneWidget);

      expect(find.text('Write to Card'), findsOneWidget);
      expect(find.text('Add product, case name & quantity'), findsOneWidget);

      expect(find.text('Read Card'), findsOneWidget);
      expect(find.text('View product details from NFC'), findsOneWidget);

      expect(find.text('Erase Card'), findsOneWidget);
      expect(find.text('Clear data from NFC card'), findsOneWidget);

      expect(
        find.textContaining('Use NFC to tag a product case'),
        findsOneWidget,
      );
    });

    testWidgets('NfcManagementScreen returns to dashboard on back', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const NfcManagementScreen(),
          routes: {
            AppRoutes.dashboard: (_) => const Scaffold(body: Text('Home')),
          },
        ),
      );

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.byType(NfcManagementScreen), findsNothing);
    });

    testWidgets('NfcManagementScreen returns to dashboard on system back', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const NfcManagementScreen(),
          routes: {
            AppRoutes.dashboard: (_) => const Scaffold(body: Text('Home')),
          },
        ),
      );

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Home'), findsOneWidget);
      expect(find.byType(NfcManagementScreen), findsNothing);
    });

    testWidgets('NfcWriteScreen displays Details form and stepper', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: NfcWriteScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Write to Card'), findsOneWidget);
      expect(find.text('Details'), findsOneWidget);
      expect(find.text('Scan & Write'), findsOneWidget);

      expect(find.text('Case Name'), findsOneWidget);
      expect(find.text('Product'), findsOneWidget);
      expect(find.text('Quantity'), findsOneWidget);
      expect(find.text('Imperial Blue Whisky'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('NfcReadScreen displays Scan and Search tabs', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: NfcReadScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Read Card'), findsOneWidget);
      expect(find.text('Scan Card'), findsOneWidget);
      expect(find.text('Search Case'), findsOneWidget);
      expect(find.text('Tap NFC Card'), findsOneWidget);
      expect(find.text('Scan the card to view its details.'), findsOneWidget);
      expect(
        find.text('Hold the NFC card near the back of your phone.'),
        findsOneWidget,
      );
    });

    testWidgets('NfcCaseDetailsScreen displays case info and action buttons', (
      tester,
    ) async {
      final record = NfcCaseRecord(
        caseId: 'Whisky Case 01',
        productId: 'P000412',
        productName: 'Imperial Blue Whisky',
        productSize: '750 ml',
        productCode: 'P000412',
        imageUrl: null,
        quantity: 10,
        updatedAt: DateTime(2026, 11, 3, 18, 34),
      );

      await tester.pumpWidget(
        MaterialApp(home: NfcCaseDetailsScreen(caseRecord: record)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Case Details'), findsOneWidget);
      expect(find.text('Whisky Case 01'), findsOneWidget);
      expect(find.text('Scanned'), findsOneWidget);
      expect(find.text('Imperial Blue Whisky'), findsOneWidget);
      expect(find.text('10 Units'), findsOneWidget);
      expect(find.text('Write Again'), findsOneWidget);
      expect(find.text('Erase Card'), findsOneWidget);
    });

    testWidgets('scanned case details returns to NFC management on back', (
      tester,
    ) async {
      final record = NfcCaseRecord(
        caseId: 'Case 1',
        productId: 'P1',
        productName: 'Product 1',
        quantity: 1,
        updatedAt: DateTime(2026, 11, 5),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: NfcCaseDetailsScreen(caseRecord: record),
          routes: {
            AppRoutes.nfcManagement: (_) =>
                const Scaffold(body: Text('NFC Management')),
          },
        ),
      );

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.text('NFC Management'), findsOneWidget);
      expect(find.byType(NfcCaseDetailsScreen), findsNothing);
    });

    testWidgets(
      'NfcEraseScreen displays erase dialog and confirmation buttons',
      (tester) async {
        final record = NfcCaseRecord(
          caseId: 'Whisky Case 01',
          productId: 'P000412',
          productName: 'Imperial Blue Whisky',
          quantity: 10,
          updatedAt: DateTime.now(),
        );

        await tester.pumpWidget(
          MaterialApp(home: NfcEraseScreen(caseRecord: record)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Erase Card'), findsAtLeastNWidgets(1));
        expect(find.text('Erase NFC Card?'), findsOneWidget);
        expect(
          find.text(
            'This will clear all data from the card\nand make it empty.',
          ),
          findsOneWidget,
        );
        expect(find.text('Whisky Case 01 • 10 Units'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
      },
    );
  });
}
