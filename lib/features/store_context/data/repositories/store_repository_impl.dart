import '../../../../core/network/api_exception.dart';
import '../../domain/repositories/store_repository.dart';
import '../datasources/store_remote_datasource.dart';
import '../models/store_dto.dart';

class StoreRepositoryImpl implements StoreRepository {
  final StoreRemoteDataSource remoteDataSource;

  StoreRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<StoreDto>> getMyStores() async {
    try {
      return await remoteDataSource.getMyStores();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiServerException(message: e.toString());
    }
  }

  @override
  Future<StoreDto> getStoreBySlug(String slug) async {
    try {
      return await remoteDataSource.getStoreBySlug(slug);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiServerException(message: e.toString());
    }
  }

  @override
  Future<StoreDto> createStore(String name, String slug) async {
    try {
      return await remoteDataSource.createStore(name, slug);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiServerException(message: e.toString());
    }
  }
}
