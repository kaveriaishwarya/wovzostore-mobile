import 'package:equatable/equatable.dart';
import '../../data/models/review_model.dart';

enum MerchantReviewDetailStatus {
  initial,
  loading,
  loaded,
  submitting,
  error,
}

class MerchantReviewDetailState extends Equatable {
  final MerchantReviewDetailStatus status;
  final ReviewModel? review;
  final String? errorMessage;
  final String? successMessage;

  const MerchantReviewDetailState({
    this.status = MerchantReviewDetailStatus.initial,
    this.review,
    this.errorMessage,
    this.successMessage,
  });

  bool get isLoading => status == MerchantReviewDetailStatus.loading;
  bool get isSubmitting => status == MerchantReviewDetailStatus.submitting;

  MerchantReviewDetailState copyWith({
    MerchantReviewDetailStatus? status,
    ReviewModel? review,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return MerchantReviewDetailState(
      status: status ?? this.status,
      review: review ?? this.review,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [status, review, errorMessage, successMessage];
}
