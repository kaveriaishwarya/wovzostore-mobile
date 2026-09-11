import sys

path = r'D:\Project\wovzostore\mobile\wovzo_mobile\lib\features\merchant_products\presentation\screens\merchant_product_form_screen.dart'
with open(path, 'r', encoding='utf-8') as f:
    content = f.read()

# Add imports if not present
if "import '../widgets/category_form_dialog.dart';" not in content:
    content = content.replace("import '../widgets/variant_editor_tile.dart';", "import '../widgets/variant_editor_tile.dart';\nimport '../widgets/category_form_dialog.dart';\nimport '../widgets/brand_form_dialog.dart';")

# Find the category dropdown
cat_dropdown_pattern = '''                          DropdownButtonFormField<String>(
                            initialValue: _selectedCategoryId,
                            decoration: const InputDecoration(labelText: 'Category *', border: OutlineInputBorder()),'''

new_cat_dropdown = '''                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedCategoryId,
                                  decoration: const InputDecoration(labelText: 'Category *', border: OutlineInputBorder()),
                                  items: _categories.map((c) {
                                    return DropdownMenuItem(value: c.id, child: Text(c.name));
                                  }).toList(),
                                  onChanged: (val) => setState(() => _selectedCategoryId = val),
                                  validator: (val) => val == null ? 'Please select a category' : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                tooltip: 'Add New Category',
                                onPressed: () async {
                                  final newCategory = await showDialog<CategoryModel>(
                                    context: context,
                                    builder: (_) => const CategoryFormDialog(),
                                  );
                                  if (newCategory != null) {
                                    setState(() {
                                      _categories.add(newCategory);
                                      _selectedCategoryId = newCategory.id;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),'''

content = content.replace('''                          DropdownButtonFormField<String>(
                            initialValue: _selectedCategoryId,
                            decoration: const InputDecoration(labelText: 'Category *', border: OutlineInputBorder()),
                            items: _categories.map((c) {
                              return DropdownMenuItem(value: c.id, child: Text(c.name));
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedCategoryId = val),
                            validator: (val) => val == null ? 'Please select a category' : null,
                          ),''', new_cat_dropdown)

# Find the brand dropdown
brand_dropdown_pattern = '''                          DropdownButtonFormField<String>(
                            initialValue: _selectedBrandId,
                            decoration: const InputDecoration(labelText: 'Brand (Optional)', border: OutlineInputBorder()),
                            items: _brands.map((b) {
                              return DropdownMenuItem(value: b.id, child: Text(b.name));
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedBrandId = val),
                          ),'''

new_brand_dropdown = '''                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedBrandId,
                                  decoration: const InputDecoration(labelText: 'Brand (Optional)', border: OutlineInputBorder()),
                                  items: _brands.map((b) {
                                    return DropdownMenuItem(value: b.id, child: Text(b.name));
                                  }).toList(),
                                  onChanged: (val) => setState(() => _selectedBrandId = val),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                tooltip: 'Add New Brand',
                                onPressed: () async {
                                  final newBrand = await showDialog<BrandModel>(
                                    context: context,
                                    builder: (_) => const BrandFormDialog(),
                                  );
                                  if (newBrand != null) {
                                    setState(() {
                                      _brands.add(newBrand);
                                      _selectedBrandId = newBrand.id;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),'''

content = content.replace(brand_dropdown_pattern, new_brand_dropdown)

with open(path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Modified product form screen")
