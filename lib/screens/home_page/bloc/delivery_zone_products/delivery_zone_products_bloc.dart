import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hyper_local/screens/home_page/bloc/delivery_zone_products/delivery_zone_products_event.dart';
import 'package:hyper_local/screens/home_page/bloc/delivery_zone_products/delivery_zone_products_state.dart';
import 'package:hyper_local/screens/home_page/repo/delivery_zone_products_repo.dart';
import 'package:hyper_local/screens/product_detail_page/model/product_detail_model.dart';

class DeliveryZoneProductsBloc
    extends Bloc<DeliveryZoneProductsEvent, DeliveryZoneProductsState> {
  DeliveryZoneProductsBloc() : super(DeliveryZoneProductsInitial()) {
    on<FetchDeliveryZoneProducts>(_onFetchDeliveryZoneProducts);
    on<LoadMoreDeliveryZoneProducts>(_onLoadMoreDeliveryZoneProducts);
    on<ClearDeliveryZoneProducts>(_onClearDeliveryZoneProducts);
  }

  static const int perPage = 20;

  final DeliveryZoneProductsRepository repository =
      DeliveryZoneProductsRepository();

  String selectedCategorySlug = '';
  String selectedSectionTitle = '';
  int currentPage = 1;
  bool hasReachedMax = false;
  bool isLoadingMore = false;

  List<ProductData> _parseProducts(Map<String, dynamic> data) {
    final dynamic listRaw = data['data'];
    if (listRaw is! Iterable) return [];
    return List<ProductData>.from(
      listRaw
          .whereType<Map>()
          .map((m) => ProductData.fromJson(Map<String, dynamic>.from(m))),
    );
  }

  bool _computeHasReachedMax({
    required Map<String, dynamic> data,
    required int fetchedCount,
    required int page,
  }) {
    final currentPageFromApi =
        int.tryParse((data['current_page'] ?? page).toString()) ?? page;
    final lastPageNum =
        int.tryParse((data['last_page'] ?? page).toString()) ?? page;
    return currentPageFromApi >= lastPageNum || fetchedCount < perPage;
  }

  Future<void> _onFetchDeliveryZoneProducts(
    FetchDeliveryZoneProducts event,
    Emitter<DeliveryZoneProductsState> emit,
  ) async {
    selectedCategorySlug = event.categorySlug;
    selectedSectionTitle = event.sectionTitle;
    currentPage = 1;
    hasReachedMax = false;
    isLoadingMore = false;
    emit(DeliveryZoneProductsLoading());
    try {
      final response = await repository.fetchDeliveryZoneProducts(
        perPage: perPage,
        page: currentPage,
        categorySlug: event.categorySlug,
      );

      final bool success = response['success'] == true;
      final String message = (response['message'] ?? '').toString();

      if (!success) {
        emit(DeliveryZoneProductsFailed(
          error: message.isEmpty
              ? 'Failed to fetch delivery zone products'
              : message,
        ));
        return;
      }

      final data = (response['data'] is Map)
          ? Map<String, dynamic>.from(response['data'])
          : <String, dynamic>{};
      final products = _parseProducts(data);

      final int totalProducts =
          int.tryParse((data['total'] ?? products.length).toString()) ??
              products.length;

      currentPage =
          int.tryParse((data['current_page'] ?? 1).toString()) ?? 1;
      hasReachedMax = _computeHasReachedMax(
        data: data,
        fetchedCount: products.length,
        page: currentPage,
      );

      emit(DeliveryZoneProductsLoaded(
        products: products,
        message: message,
        totalProducts: totalProducts,
        categorySlug: event.categorySlug,
        sectionTitle: event.sectionTitle,
        hasReachedMax: hasReachedMax,
      ));
    } catch (e) {
      emit(DeliveryZoneProductsFailed(error: e.toString()));
    }
  }

  Future<void> _onLoadMoreDeliveryZoneProducts(
    LoadMoreDeliveryZoneProducts event,
    Emitter<DeliveryZoneProductsState> emit,
  ) async {
    if (hasReachedMax || isLoadingMore) return;

    final currentState = state;
    if (currentState is! DeliveryZoneProductsLoaded) return;

    isLoadingMore = true;
    emit(DeliveryZoneProductsLoaded(
      products: currentState.products,
      message: currentState.message,
      totalProducts: currentState.totalProducts,
      categorySlug: currentState.categorySlug,
      sectionTitle: currentState.sectionTitle,
      hasReachedMax: currentState.hasReachedMax,
      isLoadingMore: true,
    ));

    try {
      final nextPage = currentPage + 1;
      final response = await repository.fetchDeliveryZoneProducts(
        perPage: perPage,
        page: nextPage,
        categorySlug: selectedCategorySlug,
      );

      final bool success = response['success'] == true;
      if (!success) {
        isLoadingMore = false;
        emit(currentState);
        return;
      }

      final data = (response['data'] is Map)
          ? Map<String, dynamic>.from(response['data'])
          : <String, dynamic>{};
      final newProducts = _parseProducts(data);

      currentPage =
          int.tryParse((data['current_page'] ?? nextPage).toString()) ??
              nextPage;
      hasReachedMax = _computeHasReachedMax(
        data: data,
        fetchedCount: newProducts.length,
        page: currentPage,
      );

      final updatedList = List<ProductData>.from(currentState.products);
      for (final product in newProducts) {
        if (!updatedList.any((p) => p.id == product.id)) {
          updatedList.add(product);
        }
      }

      emit(DeliveryZoneProductsLoaded(
        products: updatedList,
        message: currentState.message,
        totalProducts: currentState.totalProducts,
        categorySlug: currentState.categorySlug,
        sectionTitle: currentState.sectionTitle,
        hasReachedMax: hasReachedMax,
        isLoadingMore: false,
      ));
    } catch (_) {
      currentPage = currentPage > 1 ? currentPage - 1 : 1;
      isLoadingMore = false;
      emit(currentState);
    } finally {
      isLoadingMore = false;
    }
  }

  void _onClearDeliveryZoneProducts(
    ClearDeliveryZoneProducts event,
    Emitter<DeliveryZoneProductsState> emit,
  ) {
    selectedCategorySlug = '';
    selectedSectionTitle = '';
    currentPage = 1;
    hasReachedMax = false;
    isLoadingMore = false;
    emit(DeliveryZoneProductsInitial());
  }
}
