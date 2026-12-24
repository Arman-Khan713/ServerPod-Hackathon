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

abstract class Report
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Report._({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.status,
    bool? isDemo,
    required this.createdAt,
    this.photoBase64,
    this.latitude,
    this.longitude,
  }) : isDemo = isDemo ?? false;

  factory Report({
    int? id,
    required String title,
    required String description,
    required String category,
    required String location,
    required String status,
    bool? isDemo,
    required DateTime createdAt,
    String? photoBase64,
    double? latitude,
    double? longitude,
  }) = _ReportImpl;

  factory Report.fromJson(Map<String, dynamic> jsonSerialization) {
    return Report(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      category: jsonSerialization['category'] as String,
      location: jsonSerialization['location'] as String,
      status: jsonSerialization['status'] as String,
      isDemo: jsonSerialization['isDemo'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isDemo']),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      photoBase64: jsonSerialization['photoBase64'] as String?,
      latitude: (jsonSerialization['latitude'] as num?)?.toDouble(),
      longitude: (jsonSerialization['longitude'] as num?)?.toDouble(),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String title;

  String description;

  String category;

  String location;

  String status;

  bool isDemo;

  DateTime createdAt;

  String? photoBase64;

  double? latitude;

  double? longitude;

  /// Returns a shallow copy of this [Report]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Report copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    String? location,
    String? status,
    bool? isDemo,
    DateTime? createdAt,
    String? photoBase64,
    double? latitude,
    double? longitude,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Report',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'status': status,
      'isDemo': isDemo,
      'createdAt': createdAt.toJson(),
      if (photoBase64 != null) 'photoBase64': photoBase64,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Report',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'status': status,
      'isDemo': isDemo,
      'createdAt': createdAt.toJson(),
      if (photoBase64 != null) 'photoBase64': photoBase64,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReportImpl extends Report {
  _ReportImpl({
    int? id,
    required String title,
    required String description,
    required String category,
    required String location,
    required String status,
    bool? isDemo,
    required DateTime createdAt,
    String? photoBase64,
    double? latitude,
    double? longitude,
  }) : super._(
         id: id,
         title: title,
         description: description,
         category: category,
         location: location,
         status: status,
         isDemo: isDemo,
         createdAt: createdAt,
         photoBase64: photoBase64,
         latitude: latitude,
         longitude: longitude,
       );

  /// Returns a shallow copy of this [Report]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Report copyWith({
    Object? id = _Undefined,
    String? title,
    String? description,
    String? category,
    String? location,
    String? status,
    bool? isDemo,
    DateTime? createdAt,
    Object? photoBase64 = _Undefined,
    Object? latitude = _Undefined,
    Object? longitude = _Undefined,
  }) {
    return Report(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      status: status ?? this.status,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      photoBase64: photoBase64 is String? ? photoBase64 : this.photoBase64,
      latitude: latitude is double? ? latitude : this.latitude,
      longitude: longitude is double? ? longitude : this.longitude,
    );
  }
}
