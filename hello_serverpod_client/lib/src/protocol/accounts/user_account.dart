/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class UserAccount
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UserAccount._({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
    String? role,
    this.authUserId,
  }) : role = role ?? 'citizen';

  factory UserAccount({
    int? id,
    required String name,
    required String email,
    required String passwordHash,
    required DateTime createdAt,
    String? role,
    _isc.UuidValue? authUserId,
  }) = _UserAccountImpl;

  factory UserAccount.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserAccount(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      email: jsonSerialization['email'] as String,
      passwordHash: jsonSerialization['passwordHash'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      role: jsonSerialization['role'] as String?,
      authUserId: jsonSerialization['authUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['authUserId'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String email;

  String passwordHash;

  DateTime createdAt;

  String role;

  _isc.UuidValue? authUserId;

  /// Returns a shallow copy of this [UserAccount]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UserAccount copyWith({
    int? id,
    String? name,
    String? email,
    String? passwordHash,
    DateTime? createdAt,
    String? role,
    _isc.UuidValue? authUserId = const _isc.$UndefinedUuidValue(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserAccount',
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'createdAt': createdAt.toJson(),
      'role': role,
      if (authUserId != null) 'authUserId': authUserId?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserAccount',
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'createdAt': createdAt.toJson(),
      'role': role,
      if (authUserId != null) 'authUserId': authUserId?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserAccountImpl extends UserAccount {
  _UserAccountImpl({
    int? id,
    required String name,
    required String email,
    required String passwordHash,
    required DateTime createdAt,
    String? role,
    _isc.UuidValue? authUserId,
  }) : super._(
         id: id,
         name: name,
         email: email,
         passwordHash: passwordHash,
         createdAt: createdAt,
         role: role,
         authUserId: authUserId,
       );

  /// Returns a shallow copy of this [UserAccount]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UserAccount copyWith({
    Object? id = _Undefined,
    String? name,
    String? email,
    String? passwordHash,
    DateTime? createdAt,
    String? role,
    _isc.UuidValue? authUserId = const _isc.$UndefinedUuidValue(),
  }) {
    return UserAccount(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
      authUserId: authUserId is _isc.UndefinedSentinel
          ? this.authUserId
          : authUserId,
    );
  }
}
