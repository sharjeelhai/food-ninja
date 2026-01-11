import 'package:json_annotation/json_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'restaurant_model.g.dart';

@JsonSerializable()
class RestaurantModel {
  final String id;
  final String name;
  final String? logoUrl;
  final String? bannerUrl;
  final int etaMins;
  final double rating;
  final double deliveryFee;
  final bool isOpen;
  final String? category;
  final String? description;
  final List<String>? tags;

  RestaurantModel({
    required this.id,
    required this.name,
    this.logoUrl,
    this.bannerUrl,
    required this.etaMins,
    required this.rating,
    required this.deliveryFee,
    this.isOpen = true,
    this.category,
    this.description,
    this.tags,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) =>
      _$RestaurantModelFromJson(json);

  Map<String, dynamic> toJson() => _$RestaurantModelToJson(this);

  factory RestaurantModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RestaurantModel.fromJson({...data, 'id': doc.id});
  }

  RestaurantModel copyWith({
    String? id,
    String? name,
    String? logoUrl,
    String? bannerUrl,
    int? etaMins,
    double? rating,
    double? deliveryFee,
    bool? isOpen,
    String? category,
    String? description,
    List<String>? tags,
  }) {
    return RestaurantModel(
      id: id ?? this.id,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      etaMins: etaMins ?? this.etaMins,
      rating: rating ?? this.rating,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      isOpen: isOpen ?? this.isOpen,
      category: category ?? this.category,
      description: description ?? this.description,
      tags: tags ?? this.tags,
    );
  }
}
