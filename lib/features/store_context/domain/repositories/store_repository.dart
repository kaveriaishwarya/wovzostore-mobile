import '../../data/models/store_dto.dart';

abstract class StoreRepository {
  Future<List<StoreDto>> getMyStores();
  Future<StoreDto> getStoreBySlug(String slug);
  Future<StoreDto> createStore(String name, String slug);
}
