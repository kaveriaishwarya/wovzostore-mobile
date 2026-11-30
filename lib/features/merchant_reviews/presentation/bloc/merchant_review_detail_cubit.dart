import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/models/review_model.dart';
import '../../domain/repositories/merchant_reviews_repository.dart';
import 'merchant_review_detail_state.dart';

class MerchantReviewDetailCubit extends Cubit<MerchantReviewDetailState> {
  final MerchantReviewsRepository _repository;

  MerchantReviewDetailCubit({
    required MerchantReviewsRepository repository,
  })  : _repository = repository,
        super(const MerchantReviewDetailState());

  Future<void> loadReview(String reviewId) async {
    emit(state.copyWith(
      status: MerchantReviewDetailStatus.loading,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      final review = await _repository.getReviewById(reviewId);
      emit(state.copyWith(
        status: MerchantReviewDetailStatus.loaded,
        review: review,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantReviewDetailStatus.error,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantReviewDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<bool> approveReview(String reviewId) async {
    return _moderate(
      action: () => _repository.approveReview(reviewId),
      successMessage: 'Review approved successfully.',
    );
  }

  Future<bool> rejectReview(String reviewId, String moderationNotes) async {
    final trimmed = moderationNotes.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(errorMessage: 'Please provide rejection notes.'));
      return false;
    }
    if (trimmed.length > 500) {
      emit(state.copyWith(
          errorMessage: 'Moderation notes must not exceed 500 characters.'));
      return false;
    }
    return _moderate(
      action: () => _repository.rejectReview(reviewId, trimmed),
      successMessage: 'Review rejected.',
    );
  }

  Future<bool> hideReview(String reviewId, String moderationNotes) async {
    final trimmed = moderationNotes.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(errorMessage: 'Please provide moderation notes.'));
      return false;
    }
    if (trimmed.length > 500) {
      emit(state.copyWith(
          errorMessage: 'Moderation notes must not exceed 500 characters.'));
      return false;
    }
    return _moderate(
      action: () => _repository.hideReview(reviewId, trimmed),
      successMessage: 'Review hidden from storefront.',
    );
  }

  Future<bool> _moderate({
    required Future<ReviewModel> Function() action,
    required String successMessage,
  }) async {
    if (state.isSubmitting) return false;

    emit(state.copyWith(
      status: MerchantReviewDetailStatus.submitting,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      final updated = await action();
      emit(state.copyWith(
        status: MerchantReviewDetailStatus.loaded,
        review: updated,
        successMessage: successMessage,
      ));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantReviewDetailStatus.loaded,
        errorMessage: e.message,
      ));
      return false;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantReviewDetailStatus.loaded,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }
}
