import '../../data/models/return_summary_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/repositories/merchant_order_repository.dart';
import '../../data/models/order_model.dart';
import 'merchant_order_detail_state.dart';

class MerchantOrderDetailCubit extends Cubit<MerchantOrderDetailState> {
  final MerchantOrderRepository _repository;

  MerchantOrderDetailCubit({required MerchantOrderRepository repository})
      : _repository = repository,
        super(const MerchantOrderDetailState());

  Future<void> loadOrder(String orderId) async {
    emit(state.copyWith(status: MerchantOrderDetailStatus.loading, errorMessage: null));
    try {
      final order = await _repository.getOrderById(orderId);
      
      var returns = <ReturnSummaryModel>[];
      try {
        returns = await _repository.getReturnsForOrder(orderId);
      } catch (_) {
        // ignore return fetch errors to preserve main flow
      }

      emit(state.copyWith(
        status: MerchantOrderDetailStatus.success,
        order: order,
        returnRequests: returns,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantOrderDetailStatus.error,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantOrderDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _executeTransition(Future<OrderModel> Function() call) async {
    emit(state.copyWith(status: MerchantOrderDetailStatus.updating));
    try {
      final updatedOrder = await call();
      emit(state.copyWith(
        status: MerchantOrderDetailStatus.success,
        order: updatedOrder,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantOrderDetailStatus.error,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantOrderDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> confirmOrder(String orderId, {String? comment, String? adminId}) {
    return _executeTransition(() => _repository.confirmOrder(orderId, comment: comment, adminId: adminId));
  }

  Future<void> startProcessingOrder(String orderId, {String? comment, String? adminId}) {
    return _executeTransition(() => _repository.startProcessingOrder(orderId, comment: comment, adminId: adminId));
  }

  Future<void> packOrder(String orderId, {String? comment, String? adminId}) {
    return _executeTransition(() => _repository.packOrder(orderId, comment: comment, adminId: adminId));
  }

  Future<void> shipOrder(String orderId, {String? comment, String? adminId}) {
    return _executeTransition(() => _repository.shipOrder(orderId, comment: comment, adminId: adminId));
  }

  Future<void> markOutForDelivery(String orderId, {String? comment, String? adminId}) {
    return _executeTransition(() => _repository.markOutForDelivery(orderId, comment: comment, adminId: adminId));
  }

  Future<void> deliverOrder(String orderId, {String? comment, String? adminId}) {
    return _executeTransition(() => _repository.deliverOrder(orderId, comment: comment, adminId: adminId));
  }

  Future<void> cancelOrder(String orderId, String reason) {
    return _executeTransition(() => _repository.cancelOrder(orderId, reason));
  }

  Future<void> approveReturn(String orderId, {String? comment, String? adminId}) {
    return _executeTransition(() => _repository.approveReturn(orderId, comment: comment, adminId: adminId));
  }

  Future<void> completeReturn(String orderId, {String? comment, String? adminId}) {
    return _executeTransition(() => _repository.completeReturn(orderId, comment: comment, adminId: adminId));
  }

  bool _isFetchingInvoice = false;

  Future<void> loadInvoice(String orderId) async {
    if (_isFetchingInvoice) return;
    _isFetchingInvoice = true;

    emit(state.copyWith(isInvoiceLoading: true, invoiceError: null));
    try {
      final bytes = await _repository.getInvoice(orderId);
      emit(state.copyWith(
        isInvoiceLoading: false,
        invoiceBytes: bytes,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        isInvoiceLoading: false,
        invoiceError: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        isInvoiceLoading: false,
        invoiceError: e.toString(),
      ));
    } finally {
      _isFetchingInvoice = false;
    }
  }
  Future<void> approveCanonicalReturn(String returnRequestId, {String? internalNotes}) async {
    try {
      emit(state.copyWith(status: MerchantOrderDetailStatus.updating, errorMessage: null));
      await _repository.approveCanonicalReturn(returnRequestId, internalNotes: internalNotes);
      if (state.order != null) {
        await loadOrder(state.order!.id);
      }
    } catch (e) {
      emit(state.copyWith(
        status: MerchantOrderDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> receiveCanonicalReturn(String returnRequestId, {String? trackingNumber}) async {
    try {
      emit(state.copyWith(status: MerchantOrderDetailStatus.updating, errorMessage: null));
      await _repository.receiveCanonicalReturn(returnRequestId, trackingNumber: trackingNumber);
      if (state.order != null) {
        await loadOrder(state.order!.id);
      }
    } catch (e) {
      emit(state.copyWith(
        status: MerchantOrderDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}

