import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/merchant_return_repository.dart';
import '../../../merchant_orders/data/models/return_summary_model.dart';
import '../../../../core/network/api_exception.dart';

abstract class MerchantReturnListState extends Equatable {
  const MerchantReturnListState();

  @override
  List<Object?> get props => [];
}

class MerchantReturnListInitial extends MerchantReturnListState {}

class MerchantReturnListLoading extends MerchantReturnListState {}

class MerchantReturnListLoaded extends MerchantReturnListState {
  final List<ReturnSummaryModel> returns;

  const MerchantReturnListLoaded(this.returns);

  @override
  List<Object?> get props => [returns];
}

class MerchantReturnListError extends MerchantReturnListState {
  final String message;

  const MerchantReturnListError(this.message);

  @override
  List<Object?> get props => [message];
}

class MerchantReturnListCubit extends Cubit<MerchantReturnListState> {
  final MerchantReturnRepository repository;

  MerchantReturnListCubit({required this.repository}) : super(MerchantReturnListInitial());

  Future<void> loadReturns() async {
    emit(MerchantReturnListLoading());
    try {
      final returns = await repository.getReturns();
      emit(MerchantReturnListLoaded(returns));
    } on ApiException catch (e) {
      emit(MerchantReturnListError(e.message));
    } catch (e) {
      emit(MerchantReturnListError(e.toString()));
    }
  }
}
