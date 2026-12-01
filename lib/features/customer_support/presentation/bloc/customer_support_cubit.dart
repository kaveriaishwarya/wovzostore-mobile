import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_exception.dart';
import '../../../merchant_support/data/models/support_ticket_models.dart';
import '../../domain/repositories/customer_support_repository.dart';
import 'customer_support_state.dart';

class CustomerSupportCubit extends Cubit<CustomerSupportState> {
  final CustomerSupportRepository _repository;

  CustomerSupportCubit({required CustomerSupportRepository repository})
      : _repository = repository,
        super(const CustomerSupportState());

  static String? validateAttachment(String fileName, int sizeBytes) =>
      SupportTicketAttachmentModel.validateFile(fileName, sizeBytes);

  Future<void> loadTickets() async {
    emit(state.copyWith(status: CustomerSupportStatus.loading, clearError: true));
    try {
      final result = await _repository.getMyTickets();
      emit(state.copyWith(status: CustomerSupportStatus.loaded, tickets: result.data));
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerSupportStatus.error, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(status: CustomerSupportStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> loadTicketDetail(String ticketId) async {
    emit(state.copyWith(status: CustomerSupportStatus.loading, clearError: true));
    try {
      final detail = await _repository.getMyTicketById(ticketId);
      emit(state.copyWith(status: CustomerSupportStatus.loaded, selectedTicket: detail));
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerSupportStatus.error, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(status: CustomerSupportStatus.error, errorMessage: e.toString()));
    }
  }

  Future<bool> createTicket({
    required String subject,
    required String description,
    required int category,
    String? orderId,
  }) async {
    emit(state.copyWith(status: CustomerSupportStatus.submitting, clearError: true));
    try {
      await _repository.createTicket(
        subject: subject,
        description: description,
        category: category,
        orderId: orderId,
      );
      final result = await _repository.getMyTickets();
      emit(state.copyWith(status: CustomerSupportStatus.loaded, tickets: result.data));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerSupportStatus.loaded, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(status: CustomerSupportStatus.loaded, errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> addReply(String ticketId, String body) async {
    emit(state.copyWith(status: CustomerSupportStatus.submitting, clearError: true));
    try {
      await _repository.addReply(ticketId, body);
      final detail = await _repository.getMyTicketById(ticketId);
      emit(state.copyWith(status: CustomerSupportStatus.loaded, selectedTicket: detail));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerSupportStatus.loaded, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(status: CustomerSupportStatus.loaded, errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> uploadAttachment(
    String ticketId, {
    required List<int> bytes,
    required String fileName,
    required String contentType,
  }) async {
    final validationError = validateAttachment(fileName, bytes.length);
    if (validationError != null) {
      emit(state.copyWith(errorMessage: validationError));
      return false;
    }
    emit(state.copyWith(status: CustomerSupportStatus.submitting, clearError: true));
    try {
      await _repository.uploadAttachment(ticketId, bytes, fileName, contentType);
      final detail = await _repository.getMyTicketById(ticketId);
      emit(state.copyWith(status: CustomerSupportStatus.loaded, selectedTicket: detail));
      return true;
    } on ApiException catch (e) {
      emit(state.copyWith(status: CustomerSupportStatus.loaded, errorMessage: e.message));
      return false;
    } catch (e) {
      emit(state.copyWith(status: CustomerSupportStatus.loaded, errorMessage: e.toString()));
      return false;
    }
  }
}
