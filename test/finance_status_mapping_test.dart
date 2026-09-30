import 'package:flutter_test/flutter_test.dart';
import 'package:five_spirits/features/finance/models/finance_models.dart';

void main() {
  group('FinanceRequest status mapping', () {
    final apiStatuses = {
      'pending': FinanceStatus.pending,
      'approved': FinanceStatus.approved,
      'rejected': FinanceStatus.rejected,
      'closed': FinanceStatus.closed,
      'cancelled': FinanceStatus.cancel,
    };

    for (final entry in apiStatuses.entries) {
      test('maps ${entry.key} to ${entry.value.label}', () {
        final request = FinanceRequest.fromApi({'status': entry.key});
        expect(request.status, entry.value);
      });
    }

    test('maps cancelled status case-insensitively', () {
      final request = FinanceRequest.fromApi({'status': 'CANCELLED'});
      expect(request.status, FinanceStatus.cancel);
    });

    test('maps closed requests with cancelled timeline to Cancelled', () {
      final request = FinanceRequest.fromApi({
        'status': 'closed',
        'timeline': [
          {'status': 'cancelled'},
        ],
      });
      expect(request.status, FinanceStatus.cancel);
    });
  });
}
