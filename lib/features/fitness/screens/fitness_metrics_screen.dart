import 'dart:async';
import 'dart:io';
import 'package:carbon_tracker/core/config/app_constants.dart';
import 'package:carbon_tracker/core/widgets/modal.dart';
import 'package:carbon_tracker/database/database_helper.dart';
import 'package:carbon_tracker/database/models/activity.dart';
import 'package:carbon_tracker/database/models/user.dart';
import 'package:carbon_tracker/features/fitness/data/fitness_data.dart';
import 'package:carbon_tracker/features/fitness/services/health_service.dart';
import 'package:carbon_tracker/features/fitness/widgets/activity_card.dart';
import 'package:carbon_tracker/features/fitness/widgets/stat_card.dart';
import 'package:carbon_tracker/core/providers/user_provider.dart';
import 'package:carbon_tracker/wearable/watch_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class FitnessMetricsScreen extends ConsumerStatefulWidget {
  const FitnessMetricsScreen({super.key});

  @override
  ConsumerState<FitnessMetricsScreen> createState() =>
      _FitnessMetricsScreenState();
}

class _FitnessMetricsScreenState extends ConsumerState<FitnessMetricsScreen> {
  List<StatCardData> _stats = [];
  bool _isRefreshing = false;
  bool _permissionsGranted = false;
  double heartRate = 0.0;
  List<ActivityData> activities = [];
  late final IHealthService _healthService;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  String? activitiesError; // watch-fetch errors
  String? storedActivitiesError; // DB load errors

  @override
  void initState() {
    super.initState();
    _healthService = ref.read(healthServiceProvider);
    _onRefresh();
  }

  // Fetch health data and update the state

  Future<void> getStats() async {
    List<StatCardData> data = [];
    data = await _healthService.generateData();
    debugPrint('Generated stats: ${data.length}');
    if (!mounted) return;
    setState(() {
      _stats = data;
      _permissionsGranted = true;
    });
  }

  Future<void> _onRefresh() async {
    if (_isRefreshing) return;

    try {
      setState(() {
        _isRefreshing = true;
      });
      final user = ref.read(userProvider);

      if (user == null) {
        setState(() {
          _stats = [];
          _permissionsGranted = false;
          _isRefreshing = false;
        });

        return;
      }

      if (!await _healthService.requestPermissions()) {
        if (!mounted) return;
        setState(() {
          _stats = [];
          _permissionsGranted = false;
          _isRefreshing = false;
        });
        return;
      }

      await Future.wait([
        getStats(),
        if (Platform.isAndroid) getExerciseData(),
      ]);
    } catch (e) {
      debugPrint('Error during refresh: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  Future<void> getExerciseData() async {
    if (mounted) {
      setState(() {
        activitiesError = null;
        storedActivitiesError = null;
      });
    }

    try {
      await WatchService.getExerciseData();
    } on TimeoutException catch (e) {
      debugPrint('Timeout while fetching exercise data: $e');
      if (!mounted) return;
      setState(() {
        activitiesError =
            "Timeout while fetching exercise data. Please try again.";
      });
    } on PlatformException catch (e) {
      // Expected when no watch is connected; fall back to stored activities
      debugPrint(
        'PlatformException while fetching exercise data: ${e.message}',
      );
      if (!mounted) return;
      setState(() {
        activitiesError = "Watch is not connected or unavailable";
      });
    } on MissingPluginException catch (e) {
      debugPrint(
        'MissingPluginException while fetching exercise data: ${e.message}',
      );
      if (!mounted) return;
      setState(() {
        activitiesError = "Something went wrong! Please try again.";
      });
    } catch (e) {
      debugPrint('Error while fetching exercise data: $e');
      if (!mounted) return;
      setState(() {
        activitiesError = "Something went wrong! Please try again.";
      });
    }
    try {
      final activityData = await _dbHelper.queryAll(
        'activity_data',
        ActivityData.fromMap,
      );
      activityData.sort((a, b) => b.startTime.compareTo(a.startTime));
      if (!mounted) return;
      setState(() => activities = activityData);
    } catch (e) {
      debugPrint('Error while loading stored activities: $e');
      if (!mounted) return;
      setState(() {
        storedActivitiesError = "Couldn't refresh stored activities.";
      });
    }
  }

  // To show the current date and a greeting to the user

  Widget _buildHeader(User user) {
    String date = DateFormat("EEEE, MMM d").format(DateTime.now());
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: TextStyle(fontSize: 13, color: AppColors.subtitleText),
              ),
              const SizedBox(height: 4),
              Text(
                'Hello, ${user.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),

        if (!_isRefreshing)
          SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: IconButton(
                onPressed: _onRefresh,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.textDark,
                  size: 30,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // To show general fitness metrics like steps, distance, calories, heart rate, blood pressure, and floors climbed

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: _stats
          .map(
            (stat) => StatCard(
              icon: stat.icon,
              iconColor: stat.iconColor,
              iconBg: stat.iconBg,
              label: stat.label,
              value: stat.value,
              unit: stat.unit,
            ),
          )
          .toList(),
    );
  }

  // To show activities recorded on an Android watch via the companion watch app

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 14),

        // 1. Primary: watch error (always shown, with Retry)
        if (activitiesError != null)
          Column(
            children: [
              Center(
                child: Text(
                  activitiesError!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.subtitleText),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: _onRefresh,
                  child: const Text('Retry'),
                ),
              ),
            ],
          ),

        // 2. Secondary: DB error (always shown, even with stale data)
        if (storedActivitiesError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              children: [
                Center(
                  child: Text(
                    activities.isEmpty
                        ? storedActivitiesError!
                        : '$storedActivitiesError Showing previously loaded activities.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.subtitleText),
                  ),
                ),
                if (activitiesError == null)
                  Center(
                    child: TextButton(
                      onPressed: _onRefresh,
                      child: const Text('Retry'),
                    ),
                  ),
              ],
            ),
          ),

        // 3. Empty state: only when nothing went wrong
        if (activities.isEmpty &&
            activitiesError == null &&
            storedActivitiesError == null)
          Column(
            children: const [
              Center(
                child: Text(
                  "No activities recorded by watch yet",
                  style: TextStyle(color: AppColors.subtitleText),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),

        ListView.builder(
          itemBuilder: (context, index) =>
              ActivityCard(activity: activities[index]),
          itemCount: activities.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);

    return Scaffold(
      body: user == null
          ? const Center(
              child: Text(
                'Onboarding not completed. Please complete onboarding to view fitness metrics.',
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(user),
                    const SizedBox(height: 24),
                    _isRefreshing
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.secondaryColor,
                            ),
                          )
                        : _permissionsGranted
                        ? _buildStatsGrid()
                        : const Center(
                            child: Text(
                              'No fitness metrics available. Please ensure you have granted the necessary permissions and have health data available.',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.subtitleText,
                              ),
                            ),
                          ),
                    const SizedBox(height: 20),

                    if (!_isRefreshing)
                      GestureDetector(
                        onTap: () {
                          showInfoModal(
                            context,
                            "Why Some Health Metrics Aren’t Available",
                            metricsModalData,
                            'Close',
                          );
                        },
                        child: const Text(
                          "Can't see some metrics?",
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.secondaryColor,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),

                    const SizedBox(height: 30),

                    if (Platform.isAndroid && !_isRefreshing)
                      _buildRecentActivity(),
                  ],
                ),
              ),
            ),
    );
  }
}
