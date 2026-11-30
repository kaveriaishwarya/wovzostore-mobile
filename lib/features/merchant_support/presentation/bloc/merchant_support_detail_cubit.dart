import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/models/support_ticket_models.dart';
import '../../domain/repositories/merchant_support_repository.dart';
import 'merchant_support_detail_state.dart';

class MerchantSupportDetailCubit extends Cubit<MerchantSupportDetailState> {
  final MerchantSupportRepository _repository;

  MerchantSupportDetailCubit({required MerchantSupportRepository repository})
      : _repository = repository,
        super(const MerchantSupportDetailState());

  Future<void> loadTicket(String ticketId) async {
    emit(state.copyWith(
      status: MerchantSupportDetailStatus.loading,
      clearError: true,
      clearActionMessage: true,
    ));

    try {
      final detail = await _repository.getAdminTicketById(ticketId);
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        ticket: detail,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.error,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<bool> sendReply(
    String ticketId,
    String body, {
    bool isInternal = false,
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(errorMessage: 'Reply message cannot be empty.'));
      return false;
    }

    emit(state.copyWith(
      status: MerchantSupportDetailStatus.submitting,
      clearError: true,
      clearActionMessage: true,
    ));

    try {
      await _repository.addAdminReply(ticketId, trimmed, isInternal: isInternal);
      final updated = await _repository.getAdminTicketById(ticketId);
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        ticket: updated,
        actionMessage: isInternal ? 'Internal note added.' : 'Reply sent.',
      ));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        errorMessage: e.message,
      ));
      return false;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> updateStatus(String ticketId, SupportTicketStatus status) async {
    emit(state.copyWith(
      status: MerchantSupportDetailStatus.submitting,
      clearError: true,
      clearActionMessage: true,
    ));

    try {
      await _repository.updateStatus(ticketId, status.value);
      final updated = await _repository.getAdminTicketById(ticketId);
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        ticket: updated,
        actionMessage: 'Status updated to ${status.label}.',
      ));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        errorMessage: e.message,
      ));
      return false;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> assignTicket(
    String ticketId, {
    String? assignedToUserId,
    String? assignedToName,
  }) async {
    emit(state.copyWith(
      status: MerchantSupportDetailStatus.submitting,
      clearError: true,
      clearActionMessage: true,
    ));

    try {
      await _repository.assignTicket(
        ticketId,
        assignedToUserId: assignedToUserId,
        assignedToName: assignedToName,
      );
      final updated = await _repository.getAdminTicketById(ticketId);
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        ticket: updated,
        actionMessage: assignedToName != null && assignedToName.isNotEmpty
            ? 'Assigned to $assignedToName.'
            : 'Ticket unassigned.',
      ));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        errorMessage: e.message,
      ));
      return false;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<bool> uploadAttachment(
    String ticketId,
    List<int> bytes,
    String fileName, {
    String? contentType,
    String? messageId,
  }) async {
    final validationError =
        SupportTicketAttachmentModel.validateFile(fileName, bytes.length);
    if (validationError != null) {
      emit(state.copyWith(errorMessage: validationError));
      return false;
    }

    emit(state.copyWith(
      status: MerchantSupportDetailStatus.submitting,
      clearError: true,
      clearActionMessage: true,
    ));

    try {
      await _repository.uploadAttachment(
        ticketId,
        bytes,
        fileName,
        contentType ?? SupportTicketAttachmentModel.inferContentType(fileName),
        messageId: messageId,
      );
      final updated = await _repository.getAdminTicketById(ticketId);
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        ticket: updated,
        actionMessage: 'Attachment uploaded.',
      ));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        errorMessage: e.message,
      ));
      return false;
    } catch (e) {
      emit(state.copyWith(
        status: MerchantSupportDetailStatus.loaded,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<Uint8List?> downloadAttachment(
    String ticketId,
    SupportTicketAttachmentModel attachment,
  ) async {
    try {
      return await _repository.downloadAttachment(ticketId, attachment.id);
    } on ApiException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
      return null;
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
      return null;
    }
  }

  void clear() {
    emit(const MerchantSupportDetailState());
  }
}
