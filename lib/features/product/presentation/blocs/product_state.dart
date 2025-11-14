import 'package:equatable/equatable.dart';
import '../../data/models/product_model.dart';

abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {
  final List<ProductModel> products;
  final bool isFirstFetch;

  const ProductLoading({
    this.products = const [],
    this.isFirstFetch = true,
  });

  @override
  List<Object?> get props => [products, isFirstFetch];

  @override
  String toString() =>
      'ProductLoading(products: ${products.length}, isFirstFetch: $isFirstFetch)';
}

class ProductLoaded extends ProductState {
  final List<ProductModel> products;
  final int total;
  final bool hasReachedMax;

  const ProductLoaded({
    required this.products,
    this.total = 0,
    required this.hasReachedMax,
  });

  ProductLoaded copyWith({
    List<ProductModel>? products,
    int? total,
    bool? hasReachedMax,
  }) {
    return ProductLoaded(
      products: products ?? this.products,
      total: total ?? this.total,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [products, total, hasReachedMax];

  @override
  String toString() =>
      'ProductLoaded(total: $total, products: ${products.length}, hasReachedMax: $hasReachedMax)';
}

class ProductError extends ProductState {
  final String message;
  const ProductError(this.message);

  @override
  List<Object?> get props => [message];

  @override
  String toString() => 'ProductError(message: $message)';
}
