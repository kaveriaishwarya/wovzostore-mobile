import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/repositories/customer_order_repository.dart';
import '../utils/order_enum_labels.dart';
import 'customer_order_detail_state.dart';

class CustomerOrderDetailCubit extends Cubit<CustomerOrderDetailState> {
  final CustomerOrderRepository _repository;

  CustomerOrderDetailCubit({required CustomerOrderRepository repository})
      : _repository = repository,
        super(const CustomerOrderDetailState());

  Future<void> loadOrder(String orderId) async {
    emit(state.copyWith(status: CustomerOrderDetailStatus.loading, clearError: true));
    try {
      final order = await _repository.getOrderDetail(orderId);
      List<Map<String, dynamic>> shipments = const [];
      List<Map<String, dynamic>> returns = const [];
      try {
        shipments = await _repository.getOrderShipments(orderId);
      } catch (_) {}
      try {
        returns = await _repository.getOrderReturns(orderId);
      } catch (_) {}

      emit(state.copyWith(
        status: CustomerOrderDetailStatus.loaded,
        order: order,
        shipments: shipments,
        returns: returns,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerOrderDetailStatus.error, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(status: CustomerOrderDetailStatus.error, errorMessage: e.toString()));
    }
  }

  Future<bool> cancelOrder(String orderId, String reason) async {
    emit(state.copyWith(status: CustomerOrderDetailStatus.submitting, clearError: true));
    try {
      final updated = await _repository.cancelOrder(orderId, reason);
      emit(state.copyWith(status: CustomerOrderDetailStatus.loaded, order: updated));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerOrderDetailStatus.loaded, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(status: CustomerOrderDetailStatus.loaded, errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> requestReturn(
    String orderId, {
    required String reason,
    int type = 1,
    int returnWindowDays = 7,
  }) async {
    emit(state.copyWith(status: CustomerOrderDetailStatus.submitting, clearError: true));
    try {
      final updated = await _repository.requestReturn(
        orderId,
        reason: reason,
        type: type,
        returnWindowDays: returnWindowDays,
      );
      List<Map<String, dynamic>> returns = state.returns;
      try {
        returns = await _repository.getOrderReturns(orderId);
      } catch (_) {}
      emit(state.copyWith(
        status: CustomerOrderDetailStatus.loaded,
        order: updated,
        returns: returns,
      ));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerOrderDetailStatus.loaded, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(status: CustomerOrderDetailStatus.loaded, errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> cancelReturn(String orderId, String returnId) async {
    emit(state.copyWith(status: CustomerOrderDetailStatus.submitting, clearError: true));
    try {
      await _repository.cancelReturn(returnId);
      final returns = await _repository.getOrderReturns(orderId);
      emit(state.copyWith(status: CustomerOrderDetailStatus.loaded, returns: returns));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerOrderDetailStatus.loaded, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(status: CustomerOrderDetailStatus.loaded, errorMessage: e.toString()));
      return false;
    }
  }

  Future<String?> fetchInvoiceHtml(String orderId) async {
    try {
      final html = await _repository.getInvoiceHtml(orderId);
      emit(state.copyWith(invoiceHtml: html));
      return html;
    } catch (_) {
      return null;
    }
  }

  static bool canCancelOrder(dynamic status) {
    final label = OrderEnumLabels.orderStatus(status).toLowerCase();
    return label == 'placed' || label == 'pending' || label == 'confirmed';
  }

  static bool canRequestReturn(dynamic status) {
    return OrderEnumLabels.orderStatus(status).toLowerCase() == 'delivered';
  }

  static bool canCancelReturn(String? returnStatus) {
    final normalized = (returnStatus ?? '').toLowerCase();
    return normalized == 'requested' || normalized == 'pending' || normalized == 'returnrequested';
  }
}
