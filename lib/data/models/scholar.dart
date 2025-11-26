import 'package:json_annotation/json_annotation.dart';

part 'scholar.g.dart';

@JsonSerializable()
class Scholar {
  final int id;
  final String email;
  final String name;
  final String role;
  final String? avatar;
  final String? bio;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Scholar({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.avatar,
    this.bio,
    required this.createdAt,
    this.updatedAt,
  });

  factory Scholar.fromJson(Map<String, dynamic> json) => _$ScholarFromJson(json);
  Map<String, dynamic> toJson() => _$ScholarToJson(this);

  Scholar copyWith({
    int? id,
    String? email,
    String? name,
    String? role,
    String? avatar,
    String? bio,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Scholar(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get hasAvatar => avatar != null && avatar!.isNotEmpty;
  bool get hasBio => bio != null && bio!.isNotEmpty;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Scholar &&
        other.id == id &&
        other.email == email &&
        other.name == name &&
        other.role == role &&
        other.avatar == avatar &&
        other.bio == bio &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        email.hashCode ^
        name.hashCode ^
        role.hashCode ^
        avatar.hashCode ^
        bio.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }

  @override
  String toString() {
    return 'Scholar(id: $id, email: $email, name: $name, role: $role, avatar: $avatar, bio: $bio, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}





