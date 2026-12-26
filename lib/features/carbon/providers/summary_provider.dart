import 'package:carbon_tracker/core/providers/trips_provider.dart';
import 'package:carbon_tracker/database/models/trips.dart';
import 'package:carbon_tracker/features/carbon/constants/weekday_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carbon_tracker/features/carbon/models/summary_model.dart';

final summaryProvider = NotifierProvider<SummaryNotifier, Summary?>(
  SummaryNotifier.new,
);

class SummaryNotifier extends Notifier<Summary?> {
  @override
  Summary? build() {
    final trips = ref.watch(tripProvider);
    if (trips.isEmpty) {
      return null;
    }
    return calculateSummary(trips, DateTime.now());
  }

  void setSummary(Summary summary) {
    state = summary;
  }

  Summary? getSummary() {
    return state;
  }

  @visibleForTesting
  Summary calculateSummary(List<Trip> trips, DateTime now) {
    // 1. Calculate weekly totals

    double totalCarbonSavedToday = 0.0;
    double totalCarbonSaved = 0.0;
    Map<String, WeeklyData> weeklyData = {};

    DateTime startOfWeek = DateTime(
      now.year,
      now.month,
      now.day - now.weekday + 1,
    ); // Monday
    DateTime startOfNextWeek = DateTime(
      now.year,
      now.month,
      now.day - now.weekday + 8,
    );

    for (Trip trip in trips) {
      if (trip.date.isBefore(startOfWeek) ||
          !trip.date.isBefore(startOfNextWeek)) {
        // Skip trips not in the current week
        continue;
      }

      final dayOfWeek = WeekdayConstants.days[trip.date.weekday - 1];
      final savedKg = trip.carbonSaved / 1000;

      if (DateUtils.isSameDay(trip.date, now)) totalCarbonSavedToday += savedKg;

      totalCarbonSaved += savedKg;

      weeklyData[dayOfWeek] = WeeklyData(
        carbonSaved: (weeklyData[dayOfWeek]?.carbonSaved ?? 0) + savedKg,
      );
    }

    // 2. Create a Summary object

    Summary summary = Summary(
      totalCarbonSaved: totalCarbonSaved,
      totalCarbonSavedToday: totalCarbonSavedToday,
      summaryData: weeklyData,
    );

    return summary;
  }
}

