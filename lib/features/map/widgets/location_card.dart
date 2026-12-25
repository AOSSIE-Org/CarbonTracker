import 'package:carbon_tracker/core/config/app_constants.dart';
import 'package:carbon_tracker/features/map/models/location_type.dart';
import 'package:carbon_tracker/features/map/models/search_results.dart';
import 'package:carbon_tracker/features/map/widgets/location_row.dart';
import 'package:flutter/material.dart';

class LocationCard extends StatefulWidget {
  final SearchResult? currentLocation;
  final SearchResult? destinationLocation;
  final ValueChanged<SearchResult> onCurrentSelection;
  final ValueChanged<SearchResult> onDestinationSelection;
  final List<SearchResult?> currentLocations;
  final List<SearchResult?> destinationLocations;
  final ValueChanged<String> onCurrentChanged;
  final ValueChanged<String> onDestinationChanged;
  final VoidCallback? onLocatePressed;
  final bool isLocating;
  final bool enabled;

  const LocationCard({
    super.key,
    this.currentLocation,
    this.destinationLocation,
    required this.currentLocations,
    required this.destinationLocations,
    required this.onDestinationSelection,
    required this.onCurrentSelection,
    required this.onCurrentChanged,
    required this.onDestinationChanged,
    this.onLocatePressed,
    this.isLocating = false,
    this.enabled = true,
  });

  @override
  State<LocationCard> createState() => _LocationCardState();
}

class _LocationCardState extends State<LocationCard> {
  late final TextEditingController currentController;
  late final TextEditingController destinationController;

  @override
  void initState() {
    super.initState();
    currentController = TextEditingController(
      text: widget.currentLocation?.locationString ?? '',
    );
    destinationController = TextEditingController(
      text: widget.destinationLocation?.locationString ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant LocationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newText = widget.currentLocation?.locationString;
    if (newText != null &&
        newText != oldWidget.currentLocation?.locationString &&
        currentController.text != newText) {
      currentController.text = newText;
    }
    // Only ever written when a place is picked: typing clears the selection
    // first, and clearing the field then would eat what is being typed.
    final newDestination = widget.destinationLocation?.locationString;
    if (newDestination != null &&
        newDestination != oldWidget.destinationLocation?.locationString &&
        destinationController.text != newDestination) {
      destinationController.text = newDestination;
    }
  }

  @override
  void dispose() {
    currentController.dispose();
    destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LocationRow(
            icon: Icons.trip_origin_rounded,
            label: 'Start Location',
            placeholder: 'Search start location or use GPS',
            locations: widget.currentLocations,
            onSelection: widget.onCurrentSelection,
            controller: currentController,
            onChanged: widget.onCurrentChanged,
            type: LocationType.current,
            enabled: widget.enabled,
            trailing: widget.onLocatePressed == null
                ? null
                : SizedBox(
                    width: 34,
                    height: 34,
                    child: widget.isLocating
                        ? const Center(
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                          )
                        : IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            tooltip: 'Use current GPS location',
                            icon: const Icon(
                              Icons.gps_fixed,
                              size: 20,
                              color: AppColors.secondaryColor,
                            ),
                            onPressed: widget.enabled
                                ? widget.onLocatePressed
                                : null,
                          ),
                  ),
          ),
          if (widget.currentLocations.isEmpty &&
              widget.destinationLocations.isEmpty)
            Center(
              child: Container(
                height: 20,
                width: 1,
                color: Colors.grey.shade400,
              ),
            ),

          LocationRow(
            icon: Icons.location_on_outlined,
            label: 'Destination',
            placeholder: 'Where are you going?',
            locations: widget.destinationLocations,
            onSelection: widget.onDestinationSelection,
            controller: destinationController,
            onChanged: widget.onDestinationChanged,
            type: LocationType.destination,
            enabled: widget.enabled,
          ),
        ],
      ),
    );
  }
}
