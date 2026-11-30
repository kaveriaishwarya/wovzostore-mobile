import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/models/promotion_model.dart';
import '../../domain/repositories/merchant_promotions_repository.dart';
import 'merchant_promotion_detail_state.dart';

class MerchantPromotionDetailCubit extends Cubit<MerchantPromotionDetailState> {
  final MerchantPromotionsRepository _repository;

  MerchantPromotionDetailCubit({
    required MerchantPromotionsRepository repository,
  })  : _repository = repository,
        super(const MerchantPromotionDetailState());

  Future<void> loadPromotion(String id) async {
    emit(state.copyWith(
      status: MerchantPromotionDetailStatus.loading,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      final promo = await _repository.getPromotionById(id);
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.loaded,
        promotion: promo,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.error,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<String?> createPromotion(
    CreatePromotionRequest request, {
    bool activateImmediately = false,
  }) async {
    if (state.isSubmitting) return null;

    emit(state.copyWith(
      status: MerchantPromotionDetailStatus.submitting,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      final id = await _repository.createPromotion(request);
      if (activateImmediately && id.isNotEmpty) {
        await _repository.activatePromotion(id);
      }
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.success,
        createdId: id,
        successMessage: activateImmediately
            ? 'Created and activated successfully.'
            : 'Created as Draft successfully.',
      ));
      return id;
    } on ApiException catch (e) {
      final msg = e.statusCode == 409
          ? 'A promotion or coupon with this code already exists.'
          : e.message;
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.error,
        errorMessage: msg,
      ));
      return null;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.error,
        errorMessage: e.toString(),
      ));
      return null;
    }
  }

  Future<bool> updatePromotion(
    String id,
    UpdatePromotionRequest request,
  ) async {
    if (state.isSubmitting) return false;

    emit(state.copyWith(
      status: MerchantPromotionDetailStatus.submitting,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      await _repository.updatePromotion(id, request);
      final updated = await _repository.getPromotionById(id);
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.success,
        promotion: updated,
        successMessage: 'Promotion updated successfully.',
      ));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.error,
        errorMessage: e.message,
      ));
      return false;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> activatePromotion(String id) async {
    return _runStatusMutation(
      id: id,
      action: () => _repository.activatePromotion(id),
      successMessage: 'Promotion activated.',
    );
  }

  Future<bool> deactivatePromotion(String id) async {
    return _runStatusMutation(
      id: id,
      action: () => _repository.deactivatePromotion(id),
      successMessage: 'Promotion deactivated to Draft.',
    );
  }

  Future<bool> expirePromotion(String id) async {
    return _runStatusMutation(
      id: id,
      action: () => _repository.expirePromotion(id),
      successMessage: 'Promotion marked as Expired.',
    );
  }

  Future<bool> _runStatusMutation({
    required String id,
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    if (state.isSubmitting) return false;

    emit(state.copyWith(
      status: MerchantPromotionDetailStatus.submitting,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      await action();
      final updated = await _repository.getPromotionById(id);
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.loaded,
        promotion: updated,
        successMessage: successMessage,
      ));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.loaded,
        errorMessage: e.message,
      ));
      return false;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantPromotionDetailStatus.loaded,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }
}
