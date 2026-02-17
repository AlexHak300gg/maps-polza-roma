import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/recycle_point.dart';
import '../../../domain/repositories/recycle_points_repository.dart';

// Events
abstract class RecyclePointsEvent extends Equatable {
  const RecyclePointsEvent();

  @override
  List<Object?> get props => [];
}

class LoadRecyclePoints extends RecyclePointsEvent {
  const LoadRecyclePoints();
}

class AddRecyclePoint extends RecyclePointsEvent {
  final String name;
  final String type;
  final String address;
  final double latitude;
  final double longitude;
  final String openingTime;
  final String closingTime;
  final String? websiteUrl;
  final String? description;

  const AddRecyclePoint({
    required this.name,
    required this.type,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.openingTime,
    required this.closingTime,
    this.websiteUrl,
    this.description,
  });

  @override
  List<Object?> get props => [
        name,
        type,
        address,
        latitude,
        longitude,
        openingTime,
        closingTime,
        websiteUrl,
        description,
      ];
}

class UpdateRecyclePoint extends RecyclePointsEvent {
  final RecyclePoint point;

  const UpdateRecyclePoint(this.point);

  @override
  List<Object?> get props => [point];
}

class DeleteRecyclePoint extends RecyclePointsEvent {
  final int id;

  const DeleteRecyclePoint(this.id);

  @override
  List<Object?> get props => [id];
}

class SelectRecyclePoint extends RecyclePointsEvent {
  final RecyclePoint? point;

  const SelectRecyclePoint(this.point);

  @override
  List<Object?> get props => [point];
}

// States
abstract class RecyclePointsState extends Equatable {
  const RecyclePointsState();

  @override
  List<Object?> get props => [];
}

class RecyclePointsInitial extends RecyclePointsState {
  const RecyclePointsInitial();
}

class RecyclePointsLoading extends RecyclePointsState {
  const RecyclePointsLoading();
}

class RecyclePointsLoaded extends RecyclePointsState {
  final List<RecyclePoint> points;
  final RecyclePoint? selectedPoint;

  const RecyclePointsLoaded({
    required this.points,
    this.selectedPoint,
  });

  @override
  List<Object?> get props => [points, selectedPoint];

  RecyclePointsLoaded copyWith({
    List<RecyclePoint>? points,
    RecyclePoint? selectedPoint,
  }) {
    return RecyclePointsLoaded(
      points: points ?? this.points,
      selectedPoint: selectedPoint ?? this.selectedPoint,
    );
  }
}

class RecyclePointsError extends RecyclePointsState {
  final String message;

  const RecyclePointsError(this.message);

  @override
  List<Object?> get props => [message];
}

class RecyclePointOperationSuccess extends RecyclePointsState {
  final String message;

  const RecyclePointOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class RecyclePointsBloc
    extends Bloc<RecyclePointsEvent, RecyclePointsState> {
  final RecyclePointsRepository _recyclePointsRepository;
  List<RecyclePoint> _points = [];
  RecyclePoint? _selectedPoint;

  RecyclePointsBloc({
    required RecyclePointsRepository recyclePointsRepository,
  })  : _recyclePointsRepository = recyclePointsRepository,
        super(const RecyclePointsInitial()) {
    on<LoadRecyclePoints>(_onLoadRecyclePoints);
    on<AddRecyclePoint>(_onAddRecyclePoint);
    on<UpdateRecyclePoint>(_onUpdateRecyclePoint);
    on<DeleteRecyclePoint>(_onDeleteRecyclePoint);
    on<SelectRecyclePoint>(_onSelectRecyclePoint);
  }

  Future<void> _onLoadRecyclePoints(
    LoadRecyclePoints event,
    Emitter<RecyclePointsState> emit,
  ) async {
    emit(const RecyclePointsLoading());
    try {
      _points = await _recyclePointsRepository.getAllPoints();
      emit(RecyclePointsLoaded(points: _points, selectedPoint: _selectedPoint));
    } catch (e) {
      emit(RecyclePointsError('Ошибка загрузки данных: ${e.toString()}'));
    }
  }

  Future<void> _onAddRecyclePoint(
    AddRecyclePoint event,
    Emitter<RecyclePointsState> emit,
  ) async {
    emit(const RecyclePointsLoading());
    try {
      await _recyclePointsRepository.addPoint(
        name: event.name,
        type: event.type,
        address: event.address,
        latitude: event.latitude,
        longitude: event.longitude,
        openingTime: event.openingTime,
        closingTime: event.closingTime,
        websiteUrl: event.websiteUrl,
        description: event.description,
      );
      
      _points = await _recyclePointsRepository.getAllPoints();
      emit(RecyclePointsLoaded(points: _points, selectedPoint: _selectedPoint));
    } catch (e) {
      emit(RecyclePointsError('Ошибка добавления точки: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateRecyclePoint(
    UpdateRecyclePoint event,
    Emitter<RecyclePointsState> emit,
  ) async {
    emit(const RecyclePointsLoading());
    try {
      await _recyclePointsRepository.updatePoint(event.point);
      
      _points = await _recyclePointsRepository.getAllPoints();
      emit(RecyclePointsLoaded(points: _points, selectedPoint: _selectedPoint));
    } catch (e) {
      emit(RecyclePointsError('Ошибка обновления точки: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteRecyclePoint(
    DeleteRecyclePoint event,
    Emitter<RecyclePointsState> emit,
  ) async {
    emit(const RecyclePointsLoading());
    try {
      await _recyclePointsRepository.deletePoint(event.id);
      
      _points = await _recyclePointsRepository.getAllPoints();
      _selectedPoint = null;
      emit(RecyclePointsLoaded(points: _points, selectedPoint: _selectedPoint));
    } catch (e) {
      emit(RecyclePointsError('Ошибка удаления точки: ${e.toString()}'));
    }
  }

  Future<void> _onSelectRecyclePoint(
    SelectRecyclePoint event,
    Emitter<RecyclePointsState> emit,
  ) async {
    _selectedPoint = event.point;
    emit(RecyclePointsLoaded(points: _points, selectedPoint: _selectedPoint));
  }
}