import 'package:carbon_tracker/database/models/trips.dart';
import 'package:carbon_tracker/features/carbon/providers/summary_provider.dart';
import 'package:flutter_test/flutter_test.dart';

Trip tripAt(DateTime date) =>
    Trip(date: date, distance: 1, transportMode: 'walk', carbonSaved: 1000);

void main() {
  group('weekly carbon summary', () {
    for (final sunday in [DateTime(2026, 3, 8), DateTime(2026, 11, 1)]) {
      test('includes Sunday and excludes next Monday for $sunday', () {
        final nextMonday = DateTime(sunday.year, sunday.month, sunday.day + 1);
        final summary = SummaryNotifier().calculateSummary([
          tripAt(DateTime(sunday.year, sunday.month, sunday.day, 23, 30)),
          tripAt(nextMonday),
        ], sunday);

        expect(summary.totalCarbonSaved, 1);
        expect(summary.summaryData['sun']?.carbonSaved, 1);
        expect(summary.summaryData.containsKey('mon'), isFalse);
      });
    }
  });
}

