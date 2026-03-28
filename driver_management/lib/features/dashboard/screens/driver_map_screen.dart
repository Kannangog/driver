// lib/features/dashboard/screens/driver_map_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import '../../drivers/providers/driver_provider.dart';
import '../../drivers/models/driver_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';

class DriverMapScreen extends ConsumerStatefulWidget {
  const DriverMapScreen({super.key});

  @override
  ConsumerState<DriverMapScreen> createState() => _DriverMapScreenState();
}

class _DriverMapScreenState extends ConsumerState<DriverMapScreen> {
  @override
  Widget build(BuildContext context) {
    final driversAsync = ref.watch(activeDriversProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Map'),
        actions: [
          driversAsync.when(
            data: (drivers) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${drivers.length} Active',
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: driversAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(message: e.toString()),
        data: (drivers) {
          final activeWithLocation =
              drivers.where((d) => d.hasLocation).toList();

          if (drivers.isEmpty) {
            return const EmptyState(
              message: 'No Active Drivers',
              subtitle:
                  'No drivers are currently on duty.',
              icon: Icons.directions_car_outlined,
            );
          }

          final markers = activeWithLocation.map((d) {
            return Marker(
              markerId: MarkerId(d.userId),
              position: LatLng(d.currentLat!, d.currentLng!),
              infoWindow: InfoWindow(
                title: d.name ?? 'Driver',
                snippet: d.vehicleNumber,
                onTap: () => _showDriverDetails(context, d),
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueAzure),
            );
          }).toSet();

          final initialTarget = activeWithLocation.isNotEmpty
              ? LatLng(activeWithLocation.first.currentLat!,
                  activeWithLocation.first.currentLng!)
              : const LatLng(20.5937, 78.9629); // India center default

          return Column(
            children: [
              Expanded(
                flex: 3,
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: initialTarget,
                    zoom: 12,
                  ),
                  markers: markers,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: true,
                ),
              ),
              Expanded(
                flex: 2,
                child: _DriverList(drivers: drivers),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDriverDetails(BuildContext context, DriverModel driver) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _DriverDetailSheet(driver: driver),
    );
  }
}

class _DriverList extends StatelessWidget {
  final List<DriverModel> drivers;

  const _DriverList({required this.drivers});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            'Active Drivers',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: drivers.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) => _DriverListTile(driver: drivers[i]),
          ),
        ),
      ],
    );
  }
}

class _DriverListTile extends StatelessWidget {
  final DriverModel driver;

  const _DriverListTile({required this.driver});

  @override
  Widget build(BuildContext context) {
    final lastUpdated = driver.lastLocationUpdatedAt;
    final timeAgo = lastUpdated != null
        ? _formatTimeAgo(lastUpdated)
        : 'Unknown';

    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        child: Text(
          (driver.name ?? 'D').substring(0, 1).toUpperCase(),
          style: const TextStyle(
              color: AppColors.primary, fontWeight: FontWeight.w700),
        ),
      ),
      title: Text(
        driver.name ?? 'Driver',
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(
        driver.vehicleNumber.isEmpty
            ? 'Last seen: $timeAgo'
            : '${driver.vehicleNumber} · $timeAgo',
        style: const TextStyle(
            fontSize: 12, color: AppColors.textSecondary),
      ),
      trailing: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'ON DUTY',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.success,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  String _formatTimeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('MMM d').format(dt);
  }
}

class _DriverDetailSheet extends StatelessWidget {
  final DriverModel driver;

  const _DriverDetailSheet({required this.driver});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  (driver.name ?? 'D').substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    driver.name ?? 'Driver',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    driver.vehicleNumber,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'ON DUTY',
                  style: TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (driver.vehicleType.isNotEmpty)
            _Row('Vehicle Type', driver.vehicleType),
          if (driver.hasLocation)
            _Row('Location',
                '${driver.currentLat!.toStringAsFixed(4)}, ${driver.currentLng!.toStringAsFixed(4)}'),
          if (driver.lastLocationUpdatedAt != null)
            _Row(
              'Last Updated',
              DateFormat('MMM d, h:mm a')
                  .format(driver.lastLocationUpdatedAt!),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
