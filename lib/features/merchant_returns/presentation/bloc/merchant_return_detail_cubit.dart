import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/merchant_return_repository.dart';
import '../../data/models/return_request_model.dart';
import '../../../../core/network/api_exception.dart';

abstract class MerchantReturnDetailState extends Equatable {
  const MerchantReturnDetailState();

  @override
  List<Object?> get props => [];
}

class MerchantReturnDetailInitial extends MerchantReturnDetailState {}

class MerchantReturnDetailLoading extends MerchantReturnDetailState {}

class MerchantReturnDetailLoaded extends MerchantReturnDetailState {
  final ReturnRequestModel returnRequest;

  const MerchantReturnDetailLoaded(this.returnRequest);

  @override
  List<Object?> get props => [returnRequest];
}

class MerchantReturnDetailError extends MerchantReturnDetailState {
  final String message;
  final int? statusCode;

  const MerchantReturnDetailError(this.message, {this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

class MerchantReturnDetailActionInProgress extends MerchantReturnDetailState {
  final ReturnRequestModel returnRequest;

  const MerchantReturnDetailActionInProgress(this.returnRequest);

  @override
  List<Object?> get props => [returnRequest];
}

class MerchantReturnDetailActionSuccess extends MerchantReturnDetailState {
  final ReturnRequestModel returnRequest;
  final String message;

  const MerchantReturnDetailActionSuccess(this.returnRequest, this.message);

  @override
  List<Object?> get props => [returnRequest, message];
}

class MerchantReturnDetailActionFailure extends MerchantReturnDetailState {
  final ReturnRequestModel returnRequest;
  final String error;
  final int? statusCode;

  const MerchantReturnDetailActionFailure(this.returnRequest, this.error, {this.statusCode});

  @override
  List<Object?> get props => [returnRequest, error, statusCode];
}

class MerchantReturnDetailCubit extends Cubit<MerchantReturnDetailState> {
  final MerchantReturnRepository repository;

  MerchantReturnDetailCubit({required this.repository}) : super(MerchantReturnDetailInitial());

  Future<void> loadReturn(String id) async {
    emit(MerchantReturnDetailLoading());
    try {
      final returnRequest = await repository.getReturnById(id);
      emit(MerchantReturnDetailLoaded(returnRequest));
    } on ApiException catch (e) {
      emit(MerchantReturnDetailError(e.message, statusCode: e.statusCode));
    } catch (e) {
      emit(MerchantReturnDetailError(e.toString()));
    }
  }

  Future<void> approveReturn(String id, {String? internalNotes}) async {
    await _performAction(id, () => repository.approveReturn(id, internalNotes: internalNotes), "Return approved successfully.");
  }

  Future<void> rejectReturn(String id, String reason) async {
    await _performAction(id, () => repository.rejectReturn(id, reason), "Return rejected successfully.");
  }

  Future<void> receiveReturn(String id, {String? trackingNumber}) async {
    await _performAction(id, () => repository.receiveReturn(id, trackingNumber: trackingNumber), "Return received successfully.");
  }

  Future<void> initiateRefund(String id, double amount, RefundMethod method) async {
    await _performAction(id, () => repository.initiateRefund(id, amount, method), "Refund initiated successfully.");
  }

  Future<void> completeRefund(String id) async {
    await _performAction(id, () => repository.completeRefund(id), "Refund completed successfully.");
  }

  Future<void> _performAction(String id, Future<void> Function() action, String successMessage) async {
    if (state is MerchantReturnDetailLoaded) {
      final currentReturn = (state as MerchantReturnDetailLoaded).returnRequest;
      emit(MerchantReturnDetailActionInProgress(currentReturn));
      try {
        await action();
        // Refresh
        final updatedReturn = await repository.getReturnById(id);
        emit(MerchantReturnDetailActionSuccess(updatedReturn, successMessage));
        emit(MerchantReturnDetailLoaded(updatedReturn));
      } on ApiException catch (e) {
        emit(MerchantReturnDetailActionFailure(currentReturn, e.message, statusCode: e.statusCode));
        // Fallback to loaded state so UI stays usable
        emit(MerchantReturnDetailLoaded(currentReturn));
      } catch (e) {
        emit(MerchantReturnDetailActionFailure(currentReturn, e.toString()));
        emit(MerchantReturnDetailLoaded(currentReturn));
      }
    }
  }
}
