import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/entities/recycle_point.dart';
import '../../blocs/recycle_points/recycle_points_bloc.dart';
import '../../widgets/common_widgets.dart';

class PointFormScreen extends StatefulWidget {
  final int? pointId;

  const PointFormScreen({
    super.key,
    this.pointId,
  });

  @override
  State<PointFormScreen> createState() => _PointFormScreenState();
}

class _PointFormScreenState extends State<PointFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _addressController = TextEditingController();
  final _openingTimeController = TextEditingController();
  final _closingTimeController = TextEditingController();
  final _websiteUrlController = TextEditingController();
  final _descriptionController = TextEditingController();

  double? _latitude;
  double? _longitude;
  String? _selectedType;

  bool _isLoading = false;
  RecyclePoint? _editingPoint;

  @override
  void initState() {
    super.initState();
    if (widget.pointId != null) {
      _loadPointForEditing();
    }
  }

  void _loadPointForEditing() {
    final state = context.read<RecyclePointsBloc>().state;
    if (state is RecyclePointsLoaded) {
      _editingPoint = state.points.firstWhere(
        (p) => p.id == widget.pointId,
        orElse: () => throw Exception('Point not found'),
      );
      _populateForm();
    }
  }

  void _populateForm() {
    if (_editingPoint != null) {
      _nameController.text = _editingPoint!.name;
      _typeController.text = _editingPoint!.type;
      _selectedType = _editingPoint!.type;
      _addressController.text = _editingPoint!.address;
      _openingTimeController.text = _editingPoint!.openingTime;
      _closingTimeController.text = _editingPoint!.closingTime;
      _websiteUrlController.text = _editingPoint!.websiteUrl ?? '';
      _descriptionController.text = _editingPoint!.description ?? '';
      _latitude = _editingPoint!.latitude;
      _longitude = _editingPoint!.longitude;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _addressController.dispose();
    _openingTimeController.dispose();
    _closingTimeController.dispose();
    _websiteUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      if (widget.pointId == null) {
        // Add new point
        context.read<RecyclePointsBloc>().add(
              AddRecyclePoint(
                name: _nameController.text.trim(),
                type: _selectedType!,
                address: _addressController.text.trim(),
                latitude: _latitude ?? AppConstants.defaultLatitude,
                longitude: _longitude ?? AppConstants.defaultLongitude,
                openingTime: _openingTimeController.text.trim(),
                closingTime: _closingTimeController.text.trim(),
                websiteUrl: _websiteUrlController.text.trim().isNotEmpty
                    ? _websiteUrlController.text.trim()
                    : null,
                description: _descriptionController.text.trim().isNotEmpty
                    ? _descriptionController.text.trim()
                    : null,
              ),
            );
      } else {
        // Update existing point
        final updatedPoint = _editingPoint!.copyWith(
          name: _nameController.text.trim(),
          type: _selectedType!,
          address: _addressController.text.trim(),
          latitude: _latitude ?? _editingPoint!.latitude,
          longitude: _longitude ?? _editingPoint!.longitude,
          openingTime: _openingTimeController.text.trim(),
          closingTime: _closingTimeController.text.trim(),
          websiteUrl: _websiteUrlController.text.trim().isNotEmpty
              ? _websiteUrlController.text.trim()
              : null,
          description: _descriptionController.text.trim().isNotEmpty
              ? _descriptionController.text.trim()
              : null,
        );

        context.read<RecyclePointsBloc>().add(
              UpdateRecyclePoint(updatedPoint),
            );
      }

      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.pointId == null ? 'Новая точка' : 'Редактировать',
        ),
        actions: [
          TextButton(
            onPressed: _onSave,
            child: const Text('Сохранить'),
          ),
        ],
      ),
      body: BlocListener<RecyclePointsBloc, RecyclePointsState>(
        listener: (context, state) {
          if (state is RecyclePointsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorColor,
              ),
            );
            setState(() {
              _isLoading = false;
            });
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Name field
                CustomTextField(
                  controller: _nameController,
                  labelText: 'Название',
                  hintText: 'Название пункта приёма',
                  prefixIcon: Icons.storefront,
                  validator: (value) => Validators.validateRequired(value, 'Название'),
                ),
                const SizedBox(height: 16),

                // Type dropdown
                DropdownButtonFormField<String>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Тип вторсырья',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: AppConstants.recyclePointTypes
                      .map((type) => DropdownMenuItem(
                            value: type,
                            child: Row(
                              children: [
                                Text(
                                  AppConstants.recyclePointTypeIcons[type] ?? '♻️',
                                  style: const TextStyle(fontSize: 18),
                                ),
                                const SizedBox(width: 8),
                                Text(type),
                              ],
                            ),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedType = value;
                    });
                  },
                  validator: (value) => Validators.validateRequired(value, 'Тип вторсырья'),
                ),
                const SizedBox(height: 16),

                // Address field
                CustomTextField(
                  controller: _addressController,
                  labelText: 'Адрес',
                  hintText: 'Полный адрес пункта',
                  prefixIcon: Icons.location_on,
                  validator: (value) => Validators.validateRequired(value, 'Адрес'),
                ),
                const SizedBox(height: 16),

                // Working hours
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _openingTimeController,
                        labelText: 'Открывается',
                        hintText: '09:00',
                        prefixIcon: Icons.schedule,
                        validator: (value) => Validators.validateRequired(value, 'Время открытия'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomTextField(
                        controller: _closingTimeController,
                        labelText: 'Закрывается',
                        hintText: '18:00',
                        prefixIcon: Icons.schedule,
                        validator: (value) => Validators.validateRequired(value, 'Время закрытия'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Website URL (optional)
                CustomTextField(
                  controller: _websiteUrlController,
                  labelText: 'Сайт (необязательно)',
                  hintText: 'https://example.com',
                  prefixIcon: Icons.link,
                  keyboardType: TextInputType.url,
                  validator: Validators.validateUrl,
                ),
                const SizedBox(height: 16),

                // Description (optional)
                CustomTextField(
                  controller: _descriptionController,
                  labelText: 'Описание (необязательно)',
                  hintText: 'Дополнительная информация о пункте',
                  prefixIcon: Icons.description,
                  maxLines: 3,
                ),
                const SizedBox(height: 24),

                // Coordinates info
                if (_latitude != null && _longitude != null)
                  CustomCard(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.my_location,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Координаты',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              Text(
                                '$_latitude, $_longitude',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 32),

                // Save button
                CustomButton(
                  text: widget.pointId == null ? 'Добавить точку' : 'Сохранить',
                  onPressed: _onSave,
                  isLoading: _isLoading,
                  icon: widget.pointId == null ? Icons.add : Icons.save,
                ),

                const SizedBox(height: 16),

                // Info text
                Text(
                  'Укажите всю доступную информацию о пункте приёма вторсырья. Это поможет другим пользователям легко найти и использовать его.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}