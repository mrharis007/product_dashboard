// File: lib/features/product/presentation/blocs/product_event.dart
import '../../data/models/product_model.dart';
import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object?> get props => [];
}

class FetchProducts extends ProductEvent {
  final int skip;
  final String? search;
  final String? category;

  const FetchProducts({this.skip = 0, this.search, this.category});

  @override
  List<Object?> get props => [skip, search, category];

  @override
  String toString() => 'FetchProducts(skip: $skip, search: $search, category: $category)';
}

class AddProduct extends ProductEvent {
  final ProductModel product;
  const AddProduct(this.product);

  @override
  List<Object?> get props => [product];

  @override
  String toString() => 'AddProduct(product: ${product.title})';
}

class UpdateProduct extends ProductEvent {
  final ProductModel product;
  const UpdateProduct(this.product);

  @override
  List<Object?> get props => [product];

  @override
  String toString() => 'UpdateProduct(product: ${product.title})';
}

class DeleteProduct extends ProductEvent {
  final int id;
  const DeleteProduct(this.id);

  @override
  List<Object?> get props => [id];

  @override
  String toString() => 'DeleteProduct(id: $id)';
}
