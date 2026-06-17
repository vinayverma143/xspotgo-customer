import 'package:equatable/equatable.dart';
import 'package:hyper_local/screens/product_detail_page/model/product_detail_model.dart';

abstract class DeliveryZoneProductsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class DeliveryZoneProductsInitial extends DeliveryZoneProductsState {}

class DeliveryZoneProductsLoading extends DeliveryZoneProductsState {}

class DeliveryZoneProductsLoaded extends DeliveryZoneProductsState {
  final List<ProductData> products;
  final String message;
  final int totalProducts;
  final String categorySlug;
  final String sectionTitle;
  final bool hasReachedMax;
  final bool isLoadingMore;

  DeliveryZoneProductsLoaded({
    required this.products,
    required this.message,
    required this.totalProducts,
    this.categorySlug = '',
    this.sectionTitle = '',
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [
        products,
        message,
        totalProducts,
        categorySlug,
        sectionTitle,
        hasReachedMax,
        isLoadingMore,
      ];
}

class DeliveryZoneProductsFailed extends DeliveryZoneProductsState {
  final String error;

  DeliveryZoneProductsFailed({required this.error});

  @override
  List<Object?> get props => [error];
}
