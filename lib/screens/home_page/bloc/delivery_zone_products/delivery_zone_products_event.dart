import 'package:equatable/equatable.dart';

abstract class DeliveryZoneProductsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchDeliveryZoneProducts extends DeliveryZoneProductsEvent {
  final String categorySlug;
  final String sectionTitle;

  FetchDeliveryZoneProducts({
    this.categorySlug = '',
    this.sectionTitle = '',
  });

  @override
  List<Object?> get props => [categorySlug, sectionTitle];
}

class LoadMoreDeliveryZoneProducts extends DeliveryZoneProductsEvent {}

class ClearDeliveryZoneProducts extends DeliveryZoneProductsEvent {}
