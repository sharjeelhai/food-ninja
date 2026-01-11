// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'restaurant_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RestaurantModel _$RestaurantModelFromJson(Map<String, dynamic> json) =>
    RestaurantModel(
      id: json['id'] as String,
      name: json['name'] as String,
      logoUrl: json['logoUrl'] as String?,
      bannerUrl: json['bannerUrl'] as String?,
      etaMins: (json['etaMins'] as num).toInt(),
      rating: (json['rating'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      isOpen: json['isOpen'] as bool? ?? true,
      category: json['category'] as String?,
      description: json['description'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
    );

Map<String, dynamic> _$RestaurantModelToJson(RestaurantModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'logoUrl': instance.logoUrl,
      'bannerUrl': instance.bannerUrl,
      'etaMins': instance.etaMins,
      'rating': instance.rating,
      'deliveryFee': instance.deliveryFee,
      'isOpen': instance.isOpen,
      'category': instance.category,
      'description': instance.description,
      'tags': instance.tags,
    };
