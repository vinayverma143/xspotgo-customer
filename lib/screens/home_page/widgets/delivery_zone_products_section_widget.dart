import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hyper_local/l10n/app_localizations.dart';
import 'package:hyper_local/router/app_routes.dart';
import 'package:hyper_local/screens/home_page/bloc/delivery_zone_products/delivery_zone_products_bloc.dart';
import 'package:hyper_local/screens/home_page/bloc/delivery_zone_products/delivery_zone_products_event.dart';
import 'package:hyper_local/screens/home_page/bloc/delivery_zone_products/delivery_zone_products_state.dart';
import 'package:hyper_local/screens/product_detail_page/model/product_detail_model.dart';
import 'package:hyper_local/screens/product_listing_page/model/product_listing_type.dart';
import 'package:hyper_local/utils/widgets/custom_circular_progress_indicator.dart';

import '../../../bloc/user_cart_bloc/user_cart_bloc.dart';
import '../../../bloc/user_cart_bloc/user_cart_event.dart';
import '../../../config/helper.dart';
import '../../../model/user_cart_model/cart_sync_action.dart';
import '../../../model/user_cart_model/user_cart.dart';
import '../../../utils/widgets/custom_product_card.dart';
import '../../../utils/widgets/custom_shimmer.dart';
import '../../../utils/widgets/custom_variant_selector_bottom_sheet.dart';

class DeliveryZoneProductsSectionWidget extends StatefulWidget {
  const DeliveryZoneProductsSectionWidget({super.key});

  @override
  State<DeliveryZoneProductsSectionWidget> createState() =>
      _DeliveryZoneProductsSectionWidgetState();
}

class _DeliveryZoneProductsSectionWidgetState
    extends State<DeliveryZoneProductsSectionWidget> {
  static const String _sectionTitle = 'Products';
  static const double _loadMoreScrollThreshold = 120;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onHorizontalScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onHorizontalScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onHorizontalScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.maxScrollExtent <= 0) return;

    final isNearEnd = position.pixels >=
        position.maxScrollExtent - _loadMoreScrollThreshold;

    if (!isNearEnd) return;

    final bloc = context.read<DeliveryZoneProductsBloc>();
    final state = bloc.state;
    if (state is DeliveryZoneProductsLoaded &&
        !state.hasReachedMax &&
        !state.isLoadingMore) {
      bloc.add(LoadMoreDeliveryZoneProducts());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveryZoneProductsBloc, DeliveryZoneProductsState>(
      builder: (context, state) {
        if (state is DeliveryZoneProductsLoading) {
          return _buildLoadingShimmer(context);
        }

        if (state is DeliveryZoneProductsLoaded && state.products.isNotEmpty) {
          return _buildSection(
            context: context,
            state: state,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildLoadingShimmer(BuildContext context) {
    final isTabletDevice = isTablet(context);
    final cardWidth = isTabletDevice ? 75.w : 115.w;
    final rowHeight = 195.h;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: isTabletDevice ? 20.0 : 10.0,
              right: isTabletDevice ? 20.0 : 10.0,
              top: 12.h,
              bottom: 10.h,
            ),
            child: ShimmerWidget.rectangular(
              isBorder: true,
              height: 18,
              width: 160,
              borderRadius: 15,
            ),
          ),
          SizedBox(
            height: rowHeight,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: isTabletDevice ? 20 : 10,
              ),
              itemCount: 3,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.only(right: isTabletDevice ? 12 : 8),
                  child: ShimmerWidget.rectangular(
                    isBorder: true,
                    height: rowHeight,
                    width: cardWidth,
                    borderRadius: 15,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required DeliveryZoneProductsLoaded state,
  }) {
    final isTabletDevice = isTablet(context);
    final products = state.products;
    final useTwoRows = products.length > 3;
    final cardWidth = isTabletDevice ? 75.w : 115.w;
    final rowHeight = 195.h;
    final listHeight = useTwoRows ? (rowHeight * 2) + 8.h : rowHeight;
    final listingType = state.categorySlug.isEmpty
        ? ProductListingType.deliveryZone
        : ProductListingType.category;
    final showLoadMoreIndicator =
        state.isLoadingMore && !state.hasReachedMax;

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: isTabletDevice ? 20.0 : 10.0,
              right: isTabletDevice ? 20.0 : 10.0,
              top: 12.h,
              bottom: 10.h,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _sectionTitle,
                  style: TextStyle(
                    fontSize: isTabletDevice ? 24 : 17,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode(context) ? Colors.white : Colors.black87,
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8.r),
                  onTap: () {
                    GoRouter.of(context).push(
                      AppRoutes.productListing,
                      extra: {
                        'isTheirMoreCategory': false,
                        'title': _sectionTitle,
                        'logo': '',
                        'totalProduct': state.totalProducts.toString(),
                        'type': listingType,
                        'identifier': state.categorySlug,
                      },
                    );
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTabletDevice ? 10.w : 6.w,
                      vertical: isTabletDevice ? 4.h : 2.h,
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.seeAll,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.tertiary,
                        fontWeight: FontWeight.w500,
                        fontSize: isTabletDevice ? 18 : 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: listHeight,
            child: useTwoRows
                ? _buildTwoRowProductList(
                    context: context,
                    products: products,
                    isTabletDevice: isTabletDevice,
                    cardWidth: cardWidth,
                    rowHeight: rowHeight,
                    showLoadMoreIndicator: showLoadMoreIndicator,
                  )
                : _buildSingleRowProductList(
                    context: context,
                    products: products,
                    isTabletDevice: isTabletDevice,
                    cardWidth: cardWidth,
                    rowHeight: rowHeight,
                    showLoadMoreIndicator: showLoadMoreIndicator,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreIndicator({
    required bool isTabletDevice,
    required double cardWidth,
    required double rowHeight,
    required bool twoRows,
  }) {
    return Padding(
      padding: EdgeInsets.only(right: isTabletDevice ? 12 : 8),
      child: SizedBox(
        width: cardWidth,
        height: twoRows ? (rowHeight * 2) + 8.h : rowHeight,
        child: const Center(
          child: CustomCircularProgressIndicator(),
        ),
      ),
    );
  }

  Widget _buildSingleRowProductList({
    required BuildContext context,
    required List<ProductData> products,
    required bool isTabletDevice,
    required double cardWidth,
    required double rowHeight,
    required bool showLoadMoreIndicator,
  }) {
    final itemCount = products.length + (showLoadMoreIndicator ? 1 : 0);

    return ListView.builder(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: isTabletDevice ? 20 : 10),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index >= products.length) {
          return _buildLoadMoreIndicator(
            isTabletDevice: isTabletDevice,
            cardWidth: cardWidth,
            rowHeight: rowHeight,
            twoRows: false,
          );
        }

        return Padding(
          padding: EdgeInsets.only(right: isTabletDevice ? 12 : 8),
          child: SizedBox(
            width: cardWidth,
            height: rowHeight,
            child: _buildProductCard(
              context,
              products[index],
              isTabletDevice,
            ),
          ),
        );
      },
    );
  }

  Widget _buildTwoRowProductList({
    required BuildContext context,
    required List<ProductData> products,
    required bool isTabletDevice,
    required double cardWidth,
    required double rowHeight,
    required bool showLoadMoreIndicator,
  }) {
    final columnCount = (products.length / 2).ceil();
    final itemCount = columnCount + (showLoadMoreIndicator ? 1 : 0);

    return ListView.builder(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: isTabletDevice ? 20 : 10),
      itemCount: itemCount,
      itemBuilder: (context, columnIndex) {
        if (columnIndex >= columnCount) {
          return _buildLoadMoreIndicator(
            isTabletDevice: isTabletDevice,
            cardWidth: cardWidth,
            rowHeight: rowHeight,
            twoRows: true,
          );
        }

        final topIndex = columnIndex * 2;
        final bottomIndex = topIndex + 1;

        return Padding(
          padding: EdgeInsets.only(right: isTabletDevice ? 12 : 8),
          child: Column(
            children: [
              SizedBox(
                width: cardWidth,
                height: rowHeight,
                child: _buildProductCard(
                  context,
                  products[topIndex],
                  isTabletDevice,
                ),
              ),
              if (bottomIndex < products.length) ...[
                SizedBox(height: 8.h),
                SizedBox(
                  width: cardWidth,
                  height: rowHeight,
                  child: _buildProductCard(
                    context,
                    products[bottomIndex],
                    isTabletDevice,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    ProductData data,
    bool isTabletDevice,
  ) {
    final defaultVariant = data.variants.firstWhere(
      (v) => v.isDefault == true,
      orElse: () {
        if (data.variants.isNotEmpty) return data.variants.first;
        throw Exception('No variants available for product ${data.id}');
      },
    );

    return CustomProductCard(
      productId: data.id,
      productImage: data.mainImage,
      productName: data.title,
      productSlug: data.slug,
      productPrice: defaultVariant.price.toString(),
      specialPrice: defaultVariant.specialPrice.toString(),
      productTags: [],
      estimatedDeliveryTime: data.estimatedDeliveryTime,
      ratings: double.tryParse(data.ratings.toString()) ?? 0,
      ratingCount: data.ratingCount,
      onAddToCart: () {
        if (data.variants.length > 1) {
          showVariantBottomSheet(
            variantsList: data.variants,
            productData: data,
            productImage: data.mainImage,
            quantityStepSize: data.quantityStepSize,
            context: context,
          );
        } else {
          final item = UserCart(
            productId: data.id.toString(),
            variantId: defaultVariant.id.toString(),
            variantName: defaultVariant.title.toString(),
            vendorId: defaultVariant.storeId.toString(),
            name: data.title,
            image: data.mainImage,
            price: defaultVariant.specialPrice.toDouble(),
            originalPrice: defaultVariant.price.toDouble(),
            quantity: data.quantityStepSize,
            serverCartItemId: null,
            syncAction: CartSyncAction.add,
            updatedAt: DateTime.now(),
            minQty: data.minimumOrderQuantity,
            maxQty: data.totalAllowedQuantity,
            isOutOfStock: defaultVariant.stock <= 0,
            isSynced: false,
          );
          context.read<CartBloc>().add(AddToCart(item: item, context: context));
        }
      },
      variantCount: data.variants.length,
      onVariantSelectorRequested: data.variants.length > 1
          ? () => showVariantBottomSheet(
                variantsList: data.variants,
                productData: data,
                productImage: data.mainImage,
                quantityStepSize: data.quantityStepSize,
                context: context,
              )
          : null,
      isStoreOpen: data.storeStatus?.isOpen ?? true,
      isWishListed: data.favorite.isNotEmpty,
      productVariantId: defaultVariant.id,
      storeId: defaultVariant.storeId,
      wishlistItemId:
          data.favorite.isNotEmpty ? data.favorite.first.id ?? 0 : 0,
      totalStocks: defaultVariant.stock,
      imageFit: data.imageFit,
      quantityStepSize: data.quantityStepSize,
      minQty: data.minimumOrderQuantity,
      totalAllowedQuantity: data.totalAllowedQuantity,
      indicator: data.indicator,
    );
  }
}
