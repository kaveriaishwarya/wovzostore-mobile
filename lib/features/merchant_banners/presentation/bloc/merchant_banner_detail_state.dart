import 'package:equatable/equatable.dart';
import '../../data/models/merchant_banner_model.dart';

enum MerchantBannerDetailStatus {
  initial,
  loading,
  loaded,
  submitting,
  deleted,
  error,
}

class MerchantBannerDetailState extends Equatable {
  final MerchantBannerDetailStatus status;
  final MerchantBannerModel? banner;
  final String? errorMessage;
  final String? successMessage;

  const MerchantBannerDetailState({
    this.status = MerchantBannerDetailStatus.initial,
    this.banner,
    this.errorMessage,
    this.successMessage,
  });

  bool get isLoading => status == MerchantBannerDetailStatus.loading;
  bool get isSubmitting => status == MerchantBannerDetailStatus.submitting;

  MerchantBannerDetailState copyWith({
    MerchantBannerDetailStatus? status,
    MerchantBannerModel? banner,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return MerchantBannerDetailState(
      status: status ?? this.status,
      banner: banner ?? this.banner,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [status, banner, errorMessage, successMessage];
}
