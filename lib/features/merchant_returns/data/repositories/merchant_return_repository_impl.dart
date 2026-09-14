import '../../../../core/network/api_exception.dart';
import '../../domain/repositories/merchant_return_repository.dart';
import '../datasources/merchant_return_remote_datasource.dart';
import '../models/return_request_model.dart';
import '../../../merchant_orders/data/models/return_summary_model.dart';
import 'package:dio/dio.dart';

class MerchantReturnRepositoryImpl implements MerchantReturnRepository {
  final MerchantReturnRemoteDataSource remoteDataSource;

  MerchantReturnRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<ReturnSummaryModel>> getReturns() async {
    try {
      final data = await remoteDataSource.getReturns();
      return data.map((json) => ReturnSummaryModel.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiServerException(message: e.toString());
    }
  }

  @override
  Future<ReturnRequestModel> getReturnById(String id) async {
    try {
      final data = await remoteDataSource.getReturnById(id);
      return ReturnRequestModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiServerException(message: e.toString());
    }
  }

  @override
  Future<void> approveReturn(String id, {String? internalNotes}) async {
    try {
      await remoteDataSource.approveReturn(id, internalNotes: internalNotes);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiServerException(message: e.toString());
    }
  }

  @override
  Future<void> rejectReturn(String id, String reason) async {
    try {
      await remoteDataSource.rejectReturn(id, reason);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiServerException(message: e.toString());
    }
  }

  @override
  Future<void> receiveReturn(String id, {String? trackingNumber}) async {
    try {
      await remoteDataSource.receiveReturn(id, trackingNumber: trackingNumber);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiServerException(message: e.toString());
    }
  }

  @override
  Future<void> initiateRefund(String id, double amount, RefundMethod method) async {
    try {
      int methodValue = 1;
      switch (method) {
        case RefundMethod.originalPayment: methodValue = 1; break;
        case RefundMethod.storeCredit: methodValue = 2; break;
        case RefundMethod.bankTransfer: methodValue = 3; break;
        case RefundMethod.wallet: methodValue = 4; break;
        default: methodValue = 1; break;
      }
      await remoteDataSource.initiateRefund(id, amount, methodValue);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiServerException(message: e.toString());
    }
  }

  @override
  Future<void> completeRefund(String id) async {
    try {
      await remoteDataSource.completeRefund(id);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw ApiServerException(message: e.toString());
    }
  }
}
