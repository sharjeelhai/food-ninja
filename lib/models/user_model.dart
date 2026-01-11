import 'package:json_annotation/json_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String uid;
  final String email;
  final String name;
  final String?  phone;
  final String? avatarUrl;
  @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this. email,
    required this.name,
    this.phone,
    this.avatarUrl,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel. fromJson({... data, 'uid': doc.id});
  }

  UserModel copyWith({
    String?  uid,
    String? email,
    String? name,
    String? phone,
    String?  avatarUrl,
    DateTime?  createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this. email,
      name: name ??  this.name,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ??  this.avatarUrl,
      createdAt: createdAt ??  this.createdAt,
    );
  }

  static DateTime _timestampFromJson(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return timestamp. toDate();
    }
    return DateTime.parse(timestamp as String);
  }

  static dynamic _timestampToJson(DateTime date) => Timestamp.fromDate(date);
}