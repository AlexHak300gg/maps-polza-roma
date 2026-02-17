import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../blocs/recycle_points/recycle_points_bloc.dart';
import '../../widgets/common_widgets.dart';
import 'point_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  LatLng _center = const LatLng(
    AppConstants.defaultLatitude,
    AppConstants.defaultLongitude,
  );

  @override
  void initState() {
    super.initState();
    context.read<RecyclePointsBloc>().add(const LoadRecyclePoints());
  }

  void _onAddPointPressed() {
    context.push('/point/add');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Карта пунктов приёма'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _onAddPointPressed,
          ),
        ],
      ),
      body: BlocBuilder<RecyclePointsBloc, RecyclePointsState>(
        builder: (context, state) {
          return Stack(
            children: [
              // Map
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  center: _center,
                  zoom: AppConstants.defaultZoom,
                  minZoom: 3,
                  maxZoom: 18,
                  onTap: (tapPosition, point) {
                    // Deselect point when tapping on map
                    context
                        .read<RecyclePointsBloc>()
                        .add(const SelectRecyclePoint(null));
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.eco_point',
                  ),
                  // Markers
                  if (state is RecyclePointsLoaded)
                    ...state.points.map((point) {
                      final isSelected =
                          state.selectedPoint?.id == point.id;
                      return MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(point.latitude, point.longitude),
                            width: 40,
                            height: 40,
                            child: GestureDetector(
                              onTap: () {
                                context
                                    .read<RecyclePointsBloc>()
                                    .add(SelectRecyclePoint(point));
                                context.push('/point/${point.id}');
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppTheme.accentColor
                                      : AppTheme.primaryColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.recycling,
                                  color: Colors.white,
                                  size: isSelected ? 22 : 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  // Selected point popup
                  if (state is RecyclePointsLoaded &&
                      state.selectedPoint != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(
                            state.selectedPoint!.latitude,
                            state.selectedPoint!.longitude,
                          ),
                          width: 300,
                          height: 200,
                          child: Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              Positioned(
                                bottom: -10,
                                child: Container(
                                  width: 0,
                                  height: 0,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: -5,
                                child: Container(
                                  width: 0,
                                  height: 0,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        state.selectedPoint!.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Container(
                                            width: 16,
                                            height: 16,
                                            decoration: BoxDecoration(
                                              color: AppTheme.secondaryColor,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: Text(
                                                AppConstants.recyclePointTypeIcons[state.selectedPoint!.type] ?? '♻️',
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            state.selectedPoint!.type,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: AppTheme.textSecondary,
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.access_time,
                                            size: 14,
                                            color: AppTheme.textSecondary,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            state.selectedPoint!.openingTime,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: AppTheme.textSecondary,
                                                ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '-',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: AppTheme.textSecondary,
                                                ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            state.selectedPoint!.closingTime,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: AppTheme.textSecondary,
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          TextButton(
                                            onPressed: () => context
                                                .push('/point/${state.selectedPoint!.id}'),
                                            child: const Text('Подробнее'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () {
                                              context
                                                  .read<RecyclePointsBloc>()
                                                  .add(
                                                    const SelectRecyclePoint(
                                                      null,
                                                    ),
                                                  );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              minimumSize: const Size(30, 24),
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              size: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              // Loading indicator
              if (state is RecyclePointsLoading)
                const LoadingIndicator(message: 'Загрузка карты...'),
              // Error state
              if (state is RecyclePointsError)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: CustomCard(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppTheme.errorColor,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Ошибка загрузки карты',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.message,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppTheme.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => context
                                .read<RecyclePointsBloc>()
                                .add(const LoadRecyclePoints()),
                            child: const Text('Повторить'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      // Floating Action Button for adding points
      floatingActionButton: BlocBuilder<RecyclePointsBloc, RecyclePointsState>(
        builder: (context, state) {
          return FloatingActionButton(
            onPressed: _onAddPointPressed,
            backgroundColor: AppTheme.accentColor,
            foregroundColor: Colors.white,
            child: const Icon(Icons.add),
          );
        },
      ),
    );
  }
}