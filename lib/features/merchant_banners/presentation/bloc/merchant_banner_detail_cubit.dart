import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/datasources/merchant_banners_remote_datasource.dart';
import '../../data/models/merchant_banner_model.dart';
import '../../domain/repositories/merchant_banners_repository.dart';
import 'merchant_banner_detail_state.dart';

class MerchantBannerDetailCubit extends Cubit<MerchantBannerDetailState> {
  final MerchantBannersRepository _repository;

  MerchantBannerDetailCubit({
    required MerchantBannersRepository repository,
  })  : _repository = repository,
        super(const MerchantBannerDetailState());

  Future<void> loadBanner(String id) async {
    emit(state.copyWith(
      status: MerchantBannerDetailStatus.loading,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      final banner = await _repository.getBannerById(id);
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.loaded,
        banner: banner,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.error,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<MerchantBannerModel?> createBanner(
    CreateBannerRequest request, {
    String? localImagePath,
    String? localImageName,
    int? localImageBytes,
  }) async {
    if (state.isSubmitting) return null;

    if (localImagePath != null) {
      final validationErr = MerchantBannersRemoteDataSourceImpl.validateImageFile(
        localImageName ?? localImagePath,
        localImageBytes ?? 0,
      );
      if (validationErr != null) {
        emit(state.copyWith(
          status: MerchantBannerDetailStatus.error,
          errorMessage: validationErr,
        ));
        return null;
      }
    }

    emit(state.copyWith(
      status: MerchantBannerDetailStatus.submitting,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      var imageUrl = request.imageUrl;
      if (localImagePath != null) {
        imageUrl = await _repository.uploadBannerImage(
          localImagePath,
          fileName: localImageName,
        );
      }

      final created = await _repository.createBanner(
        CreateBannerRequest(
          title: request.title,
          imageUrl: imageUrl,
          linkType: request.linkType,
          linkValue: request.linkValue,
          sortOrder: request.sortOrder,
          validFrom: request.validFrom,
          validUntil: request.validUntil,
        ),
      );

      emit(state.copyWith(
        status: MerchantBannerDetailStatus.loaded,
        banner: created,
        successMessage: 'Banner created successfully.',
      ));
      return created;
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.error,
        errorMessage: e.message,
      ));
      return null;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.error,
        errorMessage: e.toString(),
      ));
      return null;
    }
  }

  Future<MerchantBannerModel?> updateBanner(
    String id,
    UpdateBannerRequest request, {
    String? localImagePath,
    String? localImageName,
    int? localImageBytes,
  }) async {
    if (state.isSubmitting) return null;

    if (localImagePath != null) {
      final validationErr = MerchantBannersRemoteDataSourceImpl.validateImageFile(
        localImageName ?? localImagePath,
        localImageBytes ?? 0,
      );
      if (validationErr != null) {
        emit(state.copyWith(
          status: MerchantBannerDetailStatus.error,
          errorMessage: validationErr,
        ));
        return null;
      }
    }

    emit(state.copyWith(
      status: MerchantBannerDetailStatus.submitting,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      var imageUrl = request.imageUrl;
      if (localImagePath != null) {
        imageUrl = await _repository.uploadBannerImage(
          localImagePath,
          fileName: localImageName,
        );
      }

      final updated = await _repository.updateBanner(
        id,
        UpdateBannerRequest(
          id: id,
          title: request.title,
          imageUrl: imageUrl,
          linkType: request.linkType,
          linkValue: request.linkValue,
          sortOrder: request.sortOrder,
          validFrom: request.validFrom,
          validUntil: request.validUntil,
        ),
      );

      emit(state.copyWith(
        status: MerchantBannerDetailStatus.loaded,
        banner: updated,
        successMessage: 'Banner updated successfully.',
      ));
      return updated;
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.error,
        errorMessage: e.message,
      ));
      return null;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.error,
        errorMessage: e.toString(),
      ));
      return null;
    }
  }

  Future<bool> activateBanner(String id) async {
    return _runAction(
      action: () async {
        await _repository.activateBanner(id);
        return _repository.getBannerById(id);
      },
      successMessage: 'Banner activated.',
    );
  }

  Future<bool> deactivateBanner(String id) async {
    return _runAction(
      action: () async {
        await _repository.deactivateBanner(id);
        return _repository.getBannerById(id);
      },
      successMessage: 'Banner deactivated.',
    );
  }

  Future<bool> deleteBanner(String id) async {
    if (state.isSubmitting) return false;

    emit(state.copyWith(
      status: MerchantBannerDetailStatus.submitting,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      await _repository.deleteBanner(id);
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.deleted,
        successMessage: 'Banner deleted.',
      ));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.loaded,
        errorMessage: e.message,
      ));
      return false;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.loaded,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> _runAction({
    required Future<MerchantBannerModel> Function() action,
    required String successMessage,
  }) async {
    if (state.isSubmitting) return false;

    emit(state.copyWith(
      status: MerchantBannerDetailStatus.submitting,
      clearError: true,
      clearSuccess: true,
    ));

    try {
      final updated = await action();
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.loaded,
        banner: updated,
        successMessage: successMessage,
      ));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.loaded,
        errorMessage: e.message,
      ));
      return false;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantBannerDetailStatus.loaded,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }
}
