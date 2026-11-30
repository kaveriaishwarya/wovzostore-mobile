import 'package:equatable/equatable.dart';
import '../../data/models/promotion_model.dart';

enum MerchantPromotionDetailStatus {
  initial,
  loading,
  loaded,
  submitting,
  success,
  error,
}

class MerchantPromotionDetailState extends Equatable {
  final MerchantPromotionDetailStatus status;
  final PromotionModel? promotion;
  final String? errorMessage;
  final String? successMessage;
  final String? createdId;

  const MerchantPromotionDetailState({
    this.status = MerchantPromotionDetailStatus.initial,
    this.promotion,
    this.errorMessage,
    this.successMessage,
    this.createdId,
  });

  bool get isLoading => status == MerchantPromotionDetailStatus.loading;
  bool get isSubmitting => status == MerchantPromotionDetailStatus.submitting;

  MerchantPromotionDetailState copyWith({
    MerchantPromotionDetailStatus? status,
    PromotionModel? promotion,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
    String? createdId,
  }) {
    return MerchantPromotionDetailState(
      status: status ?? this.status,
      promotion: promotion ?? this.promotion,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      createdId: createdId ?? this.createdId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        promotion,
        errorMessage,
        successMessage,
        createdId,
      ];
}
