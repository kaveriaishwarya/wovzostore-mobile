import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wovzo_mobile/features/merchant_returns/domain/repositories/merchant_return_repository.dart';
import 'package:wovzo_mobile/features/merchant_returns/presentation/bloc/merchant_return_detail_cubit.dart';
import 'package:wovzo_mobile/features/merchant_returns/data/models/return_request_model.dart';
import 'package:wovzo_mobile/features/merchant_orders/data/models/return_summary_model.dart';
import 'package:wovzo_mobile/core/network/api_exception.dart';

class MockMerchantReturnRepository extends Mock implements MerchantReturnRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(RefundMethod.originalPayment);
  });
  late MockMerchantReturnRepository mockRepository;
  late MerchantReturnDetailCubit cubit;

  setUp(() {
    mockRepository = MockMerchantReturnRepository();
    cubit = MerchantReturnDetailCubit(repository: mockRepository);
  });

  tearDown(() {
    cubit.close();
  });

  final testReturnRequest = ReturnRequestModel(
    id: 'req-1',
    returnNumber: 'RET-123',
    orderId: 'order-1',
    customerId: 'cust-1',
    customerComments: 'Defective',
    internalNotes: '',
    returnStatus: ReturnStatus.returnRequested,
    refundStatus: RefundStatus.notInitiated,
    requestedAtUtc: DateTime(2024, 1, 1),
    items: const [],
    totalRefundable: 100.0,
  );

  group('MerchantReturnDetailCubit', () {
    test('initial state is MerchantReturnDetailInitial', () {
      expect(cubit.state, isA<MerchantReturnDetailInitial>());
    });

    test('loadReturn emits [Loading, Loaded] on success', () async {
      when(() => mockRepository.getReturnById('req-1')).thenAnswer((_) async => testReturnRequest);
      
      final expectedStates = [
        isA<MerchantReturnDetailLoading>(),
        isA<MerchantReturnDetailLoaded>(),
      ];
      
      expectLater(cubit.stream, emitsInOrder(expectedStates));
      await cubit.loadReturn('req-1');
    });

    test('loadReturn emits [Loading, Error] on ApiException', () async {
      when(() => mockRepository.getReturnById('req-1')).thenThrow(const ApiServerException(message: 'Failed', statusCode: 404));
      
      final expectedStates = [
        isA<MerchantReturnDetailLoading>(),
        isA<MerchantReturnDetailError>().having((e) => e.statusCode, 'statusCode', 404),
      ];
      
      expectLater(cubit.stream, emitsInOrder(expectedStates));
      await cubit.loadReturn('req-1');
    });

    test('approveReturn handles 409 conflict correctly', () async {
      // First, get it into a loaded state
      when(() => mockRepository.getReturnById('req-1')).thenAnswer((_) async => testReturnRequest);
      await cubit.loadReturn('req-1');

      // Now mock approveReturn to throw a 409
      when(() => mockRepository.approveReturn('req-1', internalNotes: any(named: 'internalNotes')))
          .thenThrow(const ApiServerException(message: 'Conflict', statusCode: 409));
          
      final expectedStates = [
        isA<MerchantReturnDetailActionInProgress>(),
        isA<MerchantReturnDetailActionFailure>().having((e) => e.statusCode, 'statusCode', 409),
        isA<MerchantReturnDetailLoaded>(), // falls back to loaded to keep UI usable
      ];
      
      expectLater(cubit.stream, emitsInOrder(expectedStates));
      await cubit.approveReturn('req-1');
    });

    test('initiateRefund completes successfully and refreshes state', () async {
      when(() => mockRepository.getReturnById('req-1')).thenAnswer((_) async => testReturnRequest);
      await cubit.loadReturn('req-1');

      when(() => mockRepository.initiateRefund('req-1', 50.0, any()))
          .thenAnswer((_) async {});
      
      // The refresh call
      when(() => mockRepository.getReturnById('req-1')).thenAnswer((_) async => testReturnRequest);

      final expectedStates = [
        isA<MerchantReturnDetailActionInProgress>(),
        isA<MerchantReturnDetailActionSuccess>(),
        isA<MerchantReturnDetailLoaded>(),
      ];
      
      expectLater(cubit.stream, emitsInOrder(expectedStates));
      await cubit.initiateRefund('req-1', 50.0, RefundMethod.originalPayment);
    });
  });
}
