import sys

def modify_datasource():
    path = r'D:\Project\wovzostore\mobile\wovzo_mobile\lib\features\catalog\data\datasources\catalog_remote_datasource.dart'
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    interface_methods = '''
  Future<CategoryModel> createCategory(Map<String, dynamic> data);
  Future<CategoryModel> updateCategory(String id, Map<String, dynamic> data);
  Future<void> deleteCategory(String id);
  Future<void> activateCategory(String id);
  Future<void> deactivateCategory(String id);

  Future<BrandModel> createBrand(Map<String, dynamic> data);
  Future<BrandModel> updateBrand(String id, Map<String, dynamic> data);
  Future<void> deleteBrand(String id);
  Future<void> activateBrand(String id);
  Future<void> deactivateBrand(String id);
'''
    content = content.replace('Future<ProductModel> getProductBySlug(String slug);', 'Future<ProductModel> getProductBySlug(String slug);\n' + interface_methods)
    
    impl_methods = '''
  @override
  Future<CategoryModel> createCategory(Map<String, dynamic> data) async {
    final response = await _dio.post('/api/v1/catalog/categories', data: data);
    return CategoryModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<CategoryModel> updateCategory(String id, Map<String, dynamic> data) async {
    final response = await _dio.put('/api/v1/catalog/categories/', data: data);
    return CategoryModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _dio.delete('/api/v1/catalog/categories/');
  }

  @override
  Future<void> activateCategory(String id) async {
    await _dio.post('/api/v1/catalog/categories//activate');
  }

  @override
  Future<void> deactivateCategory(String id) async {
    await _dio.post('/api/v1/catalog/categories//deactivate');
  }

  @override
  Future<BrandModel> createBrand(Map<String, dynamic> data) async {
    final response = await _dio.post('/api/v1/catalog/brands', data: data);
    return BrandModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<BrandModel> updateBrand(String id, Map<String, dynamic> data) async {
    final response = await _dio.put('/api/v1/catalog/brands/', data: data);
    return BrandModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteBrand(String id) async {
    await _dio.delete('/api/v1/catalog/brands/');
  }

  @override
  Future<void> activateBrand(String id) async {
    await _dio.post('/api/v1/catalog/brands//activate');
  }

  @override
  Future<void> deactivateBrand(String id) async {
    await _dio.post('/api/v1/catalog/brands//deactivate');
  }
'''
    # insert before the last brace
    idx = content.rfind('}')
    content = content[:idx] + impl_methods + content[idx:]
    
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)

def modify_repo():
    path = r'D:\Project\wovzostore\mobile\wovzo_mobile\lib\features\catalog\domain\repositories\catalog_repository.dart'
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
        
    interface_methods = '''
  Future<CategoryModel> createCategory(Map<String, dynamic> data);
  Future<CategoryModel> updateCategory(String id, Map<String, dynamic> data);
  Future<void> deleteCategory(String id);
  Future<void> activateCategory(String id);
  Future<void> deactivateCategory(String id);

  Future<BrandModel> createBrand(Map<String, dynamic> data);
  Future<BrandModel> updateBrand(String id, Map<String, dynamic> data);
  Future<void> deleteBrand(String id);
  Future<void> activateBrand(String id);
  Future<void> deactivateBrand(String id);
'''
    content = content.replace('Future<ProductModel> getProductBySlug(String slug);', 'Future<ProductModel> getProductBySlug(String slug);\n' + interface_methods)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)

def modify_repo_impl():
    path = r'D:\Project\wovzostore\mobile\wovzo_mobile\lib\features\catalog\data\repositories\catalog_repository_impl.dart'
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
        
    impl_methods = '''
  @override
  Future<CategoryModel> createCategory(Map<String, dynamic> data) async {
    try {
      return await _remoteDataSource.createCategory(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<CategoryModel> updateCategory(String id, Map<String, dynamic> data) async {
    try {
      return await _remoteDataSource.updateCategory(id, data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    try {
      await _remoteDataSource.deleteCategory(id);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> activateCategory(String id) async {
    try {
      await _remoteDataSource.activateCategory(id);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> deactivateCategory(String id) async {
    try {
      await _remoteDataSource.deactivateCategory(id);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<BrandModel> createBrand(Map<String, dynamic> data) async {
    try {
      return await _remoteDataSource.createBrand(data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<BrandModel> updateBrand(String id, Map<String, dynamic> data) async {
    try {
      return await _remoteDataSource.updateBrand(id, data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> deleteBrand(String id) async {
    try {
      await _remoteDataSource.deleteBrand(id);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> activateBrand(String id) async {
    try {
      await _remoteDataSource.activateBrand(id);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  @override
  Future<void> deactivateBrand(String id) async {
    try {
      await _remoteDataSource.deactivateBrand(id);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
'''
    idx = content.rfind('}')
    content = content[:idx] + impl_methods + content[idx:]
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)

modify_datasource()
modify_repo()
modify_repo_impl()
print("done")
