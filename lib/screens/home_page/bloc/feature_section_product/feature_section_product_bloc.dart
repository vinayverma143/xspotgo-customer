import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hyper_local/screens/home_page/bloc/feature_section_product/feature_section_product_event.dart';
import 'package:hyper_local/screens/home_page/bloc/feature_section_product/feature_section_product_state.dart';
import 'package:hyper_local/screens/home_page/repo/feature_section_product_repo.dart';

import '../../model/featured_section_product_model.dart';

class FeatureSectionProductBloc extends Bloc<FeatureSectionProductEvent, FeatureSectionProductState> {
  FeatureSectionProductBloc() : super(FeatureSectionProductInitial()){
    on<FetchFeatureSectionProducts>(_onFetchFeatureSectionProducts);
    on<FetchMoreFeatureSectionProducts>(_onFetchMoreFeatureSectionProducts);
    on<ClearFeatureSectionProducts>(_onClearProducts);
    on<RefreshFeatureSectionProducts>(_onRefreshFeatureSectionProducts);
  }

  int currentPage = 0;
  int perPage = 0;
  int? lastPage;
  bool hasReachedMax = false;
  bool isLoadingMore = false;
  final repository = FeatureSectionProductRepository();
  bool isRefresh = false; // kept for behavior compatibility
  String selectedCategory = '';

  void _onClearProducts(ClearFeatureSectionProducts event, Emitter<FeatureSectionProductState> emit) {
    emit(FeatureSectionProductLoading());
  }

  Future<void> _onFetchFeatureSectionProducts(FetchFeatureSectionProducts event, Emitter<FeatureSectionProductState> emit) async {
    // Always show loading for first fetch / explicit refresh.
    if (state is! FeatureSectionProductLoaded) {
      emit(FeatureSectionProductLoading());
    } else if (!isRefresh) {
      emit(FeatureSectionProductLoading());
    }
    try{
      List<FeaturedSectionData> featureSectionProductData = [];
      perPage = 15; // default; will be updated from API response if provided
      currentPage = 1;
      hasReachedMax = false;
      selectedCategory = event.slug;

      final response = await repository.fetchFeatureSectionProduct(
        slug: event.slug,
        perPage: perPage,
        page: currentPage
      );
      final bool success = response['success'] == true;
      final String message = (response['message'] ?? '').toString();

      if (!success) {
        emit(FeatureSectionProductFailed(error: message.isEmpty ? 'Failed to fetch featured sections' : message));
        isRefresh = true;
        return;
      }

      final data = (response['data'] is Map) ? Map<String, dynamic>.from(response['data']) : <String, dynamic>{};
      final dynamic listRaw = data['data'];
      if (listRaw is Iterable) {
        featureSectionProductData = List<FeaturedSectionData>.from(
          listRaw
              .whereType<Map>()
              .map((m) => FeaturedSectionData.fromJson(Map<String, dynamic>.from(m))),
        );
      } else {
        featureSectionProductData = [];
      }

      final int currentPageFromApi = int.tryParse((data['current_page'] ?? currentPage).toString()) ?? currentPage;
      final int lastPageNum = int.tryParse((data['last_page'] ?? 1).toString()) ?? 1;
      final int perPageFromApi = int.tryParse((data['per_page'] ?? perPage).toString()) ?? perPage;
      perPage = perPageFromApi;
      currentPage = currentPageFromApi;
      hasReachedMax = currentPageFromApi >= lastPageNum || featureSectionProductData.length < perPageFromApi;

      print('FeatureSectionProductLoaded - ${featureSectionProductData.length} -- $success');
      emit(FeatureSectionProductLoaded(
        featureSectionProductData: featureSectionProductData,
        message: message,
        hasReachedMax: hasReachedMax,
      ));
      isRefresh = true;
    }catch(e){
      print('FeatureSectionProduct Failed - ${e.toString()}');
      emit(FeatureSectionProductFailed(error: e.toString()));
      isRefresh = true;
    }
  }


  Future<void> _onFetchMoreFeatureSectionProducts(FetchMoreFeatureSectionProducts event, Emitter<FeatureSectionProductState> emit) async {
    if (hasReachedMax || isLoadingMore) return;

    final currentState = state;
    if (currentState is FeatureSectionProductLoaded) {
      isLoadingMore = true;
      try {
        currentPage += 1;

        final response = await repository.fetchFeatureSectionProduct(
            slug: event.slug,
            perPage: perPage,
            page: currentPage
        );
        final bool success = response['success'] == true;
        final String message = (response['message'] ?? '').toString();
        if (!success) {
          emit(FeatureSectionProductFailed(error: message.isEmpty ? 'Failed to fetch featured sections' : message));
          return;
        }

        final data = (response['data'] is Map) ? Map<String, dynamic>.from(response['data']) : <String, dynamic>{};
        final dynamic listRaw = data['data'];
        final List<FeaturedSectionData> featureSectionProductData;
        if (listRaw is Iterable) {
          featureSectionProductData = List<FeaturedSectionData>.from(
            listRaw
                .whereType<Map>()
                .map((m) => FeaturedSectionData.fromJson(Map<String, dynamic>.from(m))),
          );
        } else {
          featureSectionProductData = [];
        }

        final int currentPageFromApi = int.tryParse((data['current_page'] ?? currentPage).toString()) ?? currentPage;
        final int lastPageNum = int.tryParse((data['last_page'] ?? currentPageFromApi).toString()) ?? currentPageFromApi;
        final int perPageFromApi = int.tryParse((data['per_page'] ?? perPage).toString()) ?? perPage;
        perPage = perPageFromApi;
        currentPage = currentPageFromApi;
        hasReachedMax = currentPageFromApi >= lastPageNum || featureSectionProductData.length < perPageFromApi;

        final updatedFeatureSectionList = List<FeaturedSectionData>.from(currentState.featureSectionProductData);

        for (final newData in featureSectionProductData) {
          if (!updatedFeatureSectionList.any((existing) => existing.id == newData.id)) {
            updatedFeatureSectionList.add(newData);
          }
        }
        print('FeatureSectionProductLoaded  ${response['message']}');
        print('FeatureSectionProductLoaded  $updatedFeatureSectionList');
        emit(FeatureSectionProductLoaded(
          featureSectionProductData: updatedFeatureSectionList,
          message: message,
          hasReachedMax: hasReachedMax
        ));

      } catch (e) {
        currentPage -= 1;
        emit(FeatureSectionProductFailed(error: e.toString()));
      } finally {
        isLoadingMore = false;
      }
    }
  }

  Future<void> _onRefreshFeatureSectionProducts(RefreshFeatureSectionProducts event, Emitter<FeatureSectionProductState> emit) async {
    emit(FeatureSectionProductLoading());
    try{
      isRefresh = false;
      add(FetchFeatureSectionProducts(slug: selectedCategory));
    }catch(e){
      emit(FeatureSectionProductFailed(error: e.toString()));
    }
  }
}