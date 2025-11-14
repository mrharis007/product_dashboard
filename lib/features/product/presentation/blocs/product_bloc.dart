// File: lib/features/product/presentation/blocs/product_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository repository;
  int _currentQueryId = 0;

  ProductBloc(this.repository) : super(ProductInitial()) {
    on<FetchProducts>(_onFetchProducts);
    on<AddProduct>(_onAddProduct);
    on<UpdateProduct>(_onUpdateProduct);
    on<DeleteProduct>(_onDeleteProduct);

    add(const FetchProducts());
  }

  Future<void> _onFetchProducts(
      FetchProducts event, Emitter<ProductState> emit) async {
    final queryId = ++_currentQueryId;
    final isSearch = event.search != null && event.search!.isNotEmpty;
    final skip = event.skip ?? 0;

    // First fetch → full loading
    if (skip == 0) {
      emit(ProductLoading(products: [], isFirstFetch: true));
    }
    // Pagination → show old data + bottom loader
    else if (state is ProductLoaded) {
      final current = state as ProductLoaded;
      emit(ProductLoading(products: current.products, isFirstFetch: false));
    }

    try {
      List<ProductModel> products = [];

      if (isSearch) {
        // Search from API
        products =
            await repository.fetchFromApi(search: event.search, skip: skip);
      } else {
        // Normal load: Always fetch from API first
        products = await repository.fetchFromApi(skip: skip);

        // Only combine local products for first fetch (skip == 0)
        if (skip == 0) {
          final localProducts = await repository.loadProducts();
          final localIds = localProducts.map((p) => p.id).toSet();
          final newFromApi =
              products.where((p) => !localIds.contains(p.id)).toList();
          products = [...localProducts, ...newFromApi];
        }
      }

      if (queryId != _currentQueryId) return;

      // Combine current and new products
      List<ProductModel> currentList = [];
      if (skip == 0) {
        currentList = products;
      } else if (state is ProductLoaded) {
        currentList = [...(state as ProductLoaded).products, ...products];
      } else if (state is ProductLoading) {
        currentList = [...(state as ProductLoading).products, ...products];
      }

      final hasReachedMax = products.length < repository.pageSize;

      emit(ProductLoaded(
        products: currentList,
        total: currentList.length,
        hasReachedMax: hasReachedMax,
      ));

      // Save only on first fetch
      if (skip == 0) {
        await repository.saveLocally(currentList);
      }
    } catch (e) {
      if (queryId != _currentQueryId) return;
      emit(ProductError(e.toString()));
    }
  }

  // ADD PRODUCT
  Future<void> _onAddProduct(
      AddProduct event, Emitter<ProductState> emit) async {
    if (state is ProductLoaded) {
      final current = state as ProductLoaded;
      final updated = [event.product, ...current.products];
      // Emit new state with updated list
      emit(ProductLoaded(
        products: updated,
        total: updated.length,
        hasReachedMax: current.hasReachedMax,
      ));
      await repository.saveLocally(updated);
    } else {
      // Handle case when state is not ProductLoaded
      final updated = [event.product];
      emit(ProductLoaded(
        products: updated,
        total: updated.length,
        hasReachedMax: false,
      ));
      await repository.saveLocally(updated);
    }
  }

  // UPDATE PRODUCT
  Future<void> _onUpdateProduct(
      UpdateProduct event, Emitter<ProductState> emit) async {
    if (state is ProductLoaded) {
      final current = state as ProductLoaded;
      final updated = current.products
          .map((p) => p.id == event.product.id ? event.product : p)
          .toList();
      // Ensure new state is emitted with updated list
      emit(ProductLoaded(
        products: updated,
        total: updated.length,
        hasReachedMax: current.hasReachedMax,
      ));
      await repository.saveLocally(updated);
    }
  }

  // DELETE PRODUCT
  Future<void> _onDeleteProduct(
      DeleteProduct event, Emitter<ProductState> emit) async {
    if (state is ProductLoaded) {
      final current = state as ProductLoaded;
      final updated = current.products.where((p) => p.id != event.id).toList();
      emit(ProductLoaded(
        products: updated,
        total: updated.length,
        hasReachedMax: current.hasReachedMax,
      ));
      await repository.saveLocally(updated);
    }
  }
}
