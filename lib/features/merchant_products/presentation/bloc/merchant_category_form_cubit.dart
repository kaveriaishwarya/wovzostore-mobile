import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../catalog/data/models/category_model.dart';
import '../../../catalog/domain/repositories/catalog_repository.dart';

enum MerchantCategoryFormStatus { initial, loading, success, error }

class MerchantCategoryFormState extends Equatable {
  final MerchantCategoryFormStatus status;
  final CategoryModel? category;
  final String? errorMessage;

  const MerchantCategoryFormState({
    this.status = MerchantCategoryFormStatus.initial,
    this.category,
    this.errorMessage,
  });

  bool get isLoading => status == MerchantCategoryFormStatus.loading;
  bool get isSuccess => status == MerchantCategoryFormStatus.success;
  bool get isError => status == MerchantCategoryFormStatus.error;

  MerchantCategoryFormState copyWith({
    MerchantCategoryFormStatus? status,
    CategoryModel? category,
    String? errorMessage,
  }) {
    return MerchantCategoryFormState(
      status: status ?? this.status,
      category: category ?? this.category,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, category, errorMessage];
}

class MerchantCategoryFormCubit extends Cubit<MerchantCategoryFormState> {
  final CatalogRepository _repository;

  MerchantCategoryFormCubit({required CatalogRepository repository})
      : _repository = repository,
        super(const MerchantCategoryFormState());

  Future<void> createCategory(Map<String, dynamic> data) async {
    emit(state.copyWith(status: MerchantCategoryFormStatus.loading));
    try {
      final category = await _repository.createCategory(data);
      emit(state.copyWith(status: MerchantCategoryFormStatus.success, category: category));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantCategoryFormStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> updateCategory(String id, Map<String, dynamic> data) async {
    emit(state.copyWith(status: MerchantCategoryFormStatus.loading));
    try {
      final category = await _repository.updateCategory(id, data);
      emit(state.copyWith(status: MerchantCategoryFormStatus.success, category: category));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantCategoryFormStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> deleteCategory(String id) async {
    emit(state.copyWith(status: MerchantCategoryFormStatus.loading));
    try {
      await _repository.deleteCategory(id);
      emit(state.copyWith(status: MerchantCategoryFormStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantCategoryFormStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> activateCategory(String id) async {
    emit(state.copyWith(status: MerchantCategoryFormStatus.loading));
    try {
      await _repository.activateCategory(id);
      emit(state.copyWith(status: MerchantCategoryFormStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantCategoryFormStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> deactivateCategory(String id) async {
    emit(state.copyWith(status: MerchantCategoryFormStatus.loading));
    try {
      await _repository.deactivateCategory(id);
      emit(state.copyWith(status: MerchantCategoryFormStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantCategoryFormStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}

