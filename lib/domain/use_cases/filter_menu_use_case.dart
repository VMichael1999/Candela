import '../models/burger_product.dart';
import '../repositories/catalog_repository.dart';

class FilterMenuUseCase {
  const FilterMenuUseCase(this._catalog);

  final CatalogRepository _catalog;

  List<BurgerProduct> call({
    required String categoryId,
    required String query,
  }) {
    final trimmed = query.trim().toLowerCase();
    return _catalog.getMenu().where((m) {
      final matchesCategory = categoryId == 'todas' || m.categoryId == categoryId;
      final matchesQuery = trimmed.isEmpty ||
          '${m.name} ${m.subtitle}'.toLowerCase().contains(trimmed);
      return matchesCategory && matchesQuery;
    }).toList();
  }
}
