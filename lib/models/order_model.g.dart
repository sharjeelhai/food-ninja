// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderModel _$OrderModelFromJson(Map<String, dynamic> json) => OrderModel(
      id: json['id'] as String?,
      userId: json['userId'] as String,
      restaurantId: json['restaurantId'] as String,
      restaurantName: json['restaurantName'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      subTotal: (json['subTotal'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      addressSnapshot: AddressModel.fromJson(
          json['addressSnapshot'] as Map<String, dynamic>),
      status: $enumDecodeNullable(_$OrderStatusEnumMap, json['status']) ??
          OrderStatus.placed,
      notes: json['notes'] as String?,
      createdAt: OrderModel._timestampFromJson(json['createdAt']),
      deliveredAt: OrderModel._timestampFromJsonNullable(json['deliveredAt']),
    );

Map<String, dynamic> _$OrderModelToJson(OrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'restaurantId': instance.restaurantId,
      'restaurantName': instance.restaurantName,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'subTotal': instance.subTotal,
      'deliveryFee': instance.deliveryFee,
      'total': instance.total,
      'addressSnapshot': instance.addressSnapshot.toJson(),
      'status': _$OrderStatusEnumMap[instance.status]!,
      'notes': instance.notes,
      'createdAt': OrderModel._timestampToJson(instance.createdAt),
      'deliveredAt': OrderModel._timestampToJsonNullable(instance.deliveredAt),
    };

const _$OrderStatusEnumMap = {
  OrderStatus.placed: 'placed',
  OrderStatus.confirmed: 'confirmed',
  OrderStatus.preparing: 'preparing',
  OrderStatus.onTheWay: 'onTheWay',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
};
