import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/recycle_point.dart';
import '../../blocs/recycle_points/recycle_points_bloc.dart';
import '../../widgets/common_widgets.dart';

class PointDetailScreen extends StatelessWidget {
  final int id;

  const PointDetailScreen({
    super.key,
    required this.id,
  });

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Невозможно открыть ссылку: $url';
    }
  }

  void _onEditPressed(BuildContext context, RecyclePoint point) {
    context.push('/point/${point.id}/edit');
  }

  void _onDeletePressed(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Удалить точку?'),
          content: const Text(
            'Это действие нельзя отменить. Точка будет удалена безвозвратно.',
          ),
          actions: [
            TextButton(
              onPressed: () => dialogContext.pop(),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () {
                dialogContext.pop();
                context.read<RecyclePointsBloc>().add(
                      DeleteRecyclePoint(id),
                    );
                context.go('/');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Подробная информация'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.textPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => context.pop(),
          ),
        ],
      ),
      body: BlocBuilder<RecyclePointsBloc, RecyclePointsState>(
        builder: (context, state) {
          if (state is RecyclePointsLoading) {
            return const LoadingIndicator(
              message: 'Загрузка информации...',
            );
          }

          if (state is RecyclePointsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppTheme.errorColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ошибка загрузки',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context
                        .read<RecyclePointsBloc>()
                        .add(const LoadRecyclePoints()),
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            );
          }

          if (state is! RecyclePointsLoaded) {
            return const SizedBox.shrink();
          }

          final point = state.points.firstWhere(
            (p) => p.id == id,
            orElse: () => throw Exception('Point not found'),
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with icon and type
                CustomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                AppConstants.recyclePointTypeIcons[point.type] ??
                                    '♻️',
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  point.type,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        color: AppTheme.primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  point.name,
                                  style:
                                      Theme.of(context).textTheme.headlineSmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (point.description.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        const Divider(),
                        Text(
                          point.description,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Information
                CustomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Информация',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        Icons.location_on,
                        'Адрес',
                        point.address,
                      ),
                      _buildInfoRow(
                        Icons.access_time,
                        'Время работы',
                        '${point.openingTime} - ${point.closingTime}',
                      ),
                      _buildInfoRow(
                        Icons.coordinates,
                        'Координаты',
                        point.coordinatesText,
                      ),
                      if (point.websiteUrl != null)
                        _buildInfoRow(
                          Icons.link,
                          'Сайт',
                          point.websiteUrl!,
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Редактировать',
                        isOutlined: true,
                        icon: Icons.edit,
                        onPressed: () => _onEditPressed(context, point),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text: 'Удалить',
                        backgroundColor: AppTheme.errorColor,
                        textColor: Colors.white,
                        icon: Icons.delete,
                        onPressed: () => _onDeletePressed(context, point.id),
                      ),
                    ),
                  ],
                ),

                if (point.websiteUrl != null) ...[
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'Открыть сайт',
                    icon: Icons.open_in_new,
                    onPressed: () => _launchUrl(point.websiteUrl!),
                  ),
                ],

                const SizedBox(height: 32),

                // Help text
                Center(
                  child: Text(
                    'Помогите сделать мир чище!',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}