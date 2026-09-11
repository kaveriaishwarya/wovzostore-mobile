import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../catalog/data/models/brand_model.dart';
import '../../../catalog/domain/repositories/catalog_repository.dart';

enum MerchantBrandFormStatus { initial, loading, success, error }

class MerchantBrandFormState extends Equatable {
  final MerchantBrandFormStatus status;
  final BrandModel? brand;
  final String? errorMessage;

  const MerchantBrandFormState({
    this.status = MerchantBrandFormStatus.initial,
    this.brand,
    this.errorMessage,
  });

  bool get isLoading => status == MerchantBrandFormStatus.loading;
  bool get isSuccess => status == MerchantBrandFormStatus.success;
  bool get isError => status == MerchantBrandFormStatus.error;

  MerchantBrandFormState copyWith({
    MerchantBrandFormStatus? status,
    BrandModel? brand,
    String? errorMessage,
  }) {
    return MerchantBrandFormState(
      status: status ?? this.status,
      brand: brand ?? this.brand,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, brand, errorMessage];
}

class MerchantBrandFormCubit extends Cubit<MerchantBrandFormState> {
  final CatalogRepository _repository;

  MerchantBrandFormCubit({required CatalogRepository repository})
      : _repository = repository,
        super(const MerchantBrandFormState());

  Future<void> createBrand(Map<String, dynamic> data) async {
    emit(state.copyWith(status: MerchantBrandFormStatus.loading));
    try {
      final brand = await _repository.createBrand(data);
      emit(state.copyWith(status: MerchantBrandFormStatus.success, brand: brand));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantBrandFormStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> updateBrand(String id, Map<String, dynamic> data) async {
    emit(state.copyWith(status: MerchantBrandFormStatus.loading));
    try {
      final brand = await _repository.updateBrand(id, data);
      emit(state.copyWith(status: MerchantBrandFormStatus.success, brand: brand));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantBrandFormStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> deleteBrand(String id) async {
    emit(state.copyWith(status: MerchantBrandFormStatus.loading));
    try {
      await _repository.deleteBrand(id);
      emit(state.copyWith(status: MerchantBrandFormStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantBrandFormStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> activateBrand(String id) async {
    emit(state.copyWith(status: MerchantBrandFormStatus.loading));
    try {
      await _repository.activateBrand(id);
      emit(state.copyWith(status: MerchantBrandFormStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantBrandFormStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  Future<void> deactivateBrand(String id) async {
    emit(state.copyWith(status: MerchantBrandFormStatus.loading));
    try {
      await _repository.deactivateBrand(id);
      emit(state.copyWith(status: MerchantBrandFormStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantBrandFormStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}

