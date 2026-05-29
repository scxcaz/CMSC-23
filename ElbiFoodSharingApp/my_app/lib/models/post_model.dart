import 'package:cloud_firestore/cloud_firestore.dart';

class PantryPost {
  final String id;

  // owner details
  final String ownerUid;
  final String ownerName;
  final bool ownerVerified;

  // basic item details
  final String title;
  final String description;

  // food details
  final List<String> tags;
  final int quantity;

  // item image
  final String imageBase64;

  // available | requested | reserved | completed | expired
  final String status;

  // request details
  final String? requesterId;
  final String? requesterName;
  final DateTime? requestedAt;

  // reservation details
  final String? reservedByUid;
  final DateTime? reservedAt;

  // qr handshake
  final String? qrCodeData;
  final bool exchangeCompleted;

  // post dates
  final DateTime createdAt;
  final DateTime expirationDate;

  // pickup details
  final String pickupLocationName;
  final double latitude;
  final double longitude;
  final DateTime? meetupTime;

  PantryPost({
    required this.id,
    required this.ownerUid,
    required this.ownerName,
    required this.ownerVerified,
    required this.title,
    required this.description,
    required this.tags,
    required this.quantity,
    required this.imageBase64,
    required this.status,
    this.requesterId,
    this.requesterName,
    this.requestedAt,
    this.reservedByUid,
    this.reservedAt,
    this.qrCodeData,
    required this.exchangeCompleted,
    required this.createdAt,
    required this.expirationDate,
    required this.pickupLocationName,
    required this.latitude,
    required this.longitude,
    this.meetupTime,
  });

  factory PantryPost.fromJson(Map<String, dynamic> json, String id) {
    return PantryPost(
      id: id,
      ownerUid: json['ownerUid'] ?? '',
      ownerName: json['ownerName'] ?? '',
      ownerVerified: json['ownerVerified'] ?? false,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      quantity: json['quantity'] ?? 1,
      imageBase64: json['imageBase64'] ?? '',
      status: json['status'] ?? 'available',

      requesterId: json['requesterId'],
      requesterName: json['requesterName'],
      requestedAt: json['requestedAt'] != null
          ? (json['requestedAt'] as Timestamp).toDate()
          : null,

      reservedByUid: json['reservedByUid'],
      reservedAt: json['reservedAt'] != null
          ? (json['reservedAt'] as Timestamp).toDate()
          : null,

      qrCodeData: json['qrCodeData'],
      exchangeCompleted: json['exchangeCompleted'] ?? false,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      expirationDate: json['expirationDate'] != null
          ? (json['expirationDate'] as Timestamp).toDate()
          : DateTime.now(),
      pickupLocationName: json['pickupLocationName'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      meetupTime: json['meetupTime'] != null
          ? (json['meetupTime'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ownerUid': ownerUid,
      'ownerName': ownerName,
      'ownerVerified': ownerVerified,
      'title': title,
      'description': description,
      'tags': tags,
      'quantity': quantity,
      'imageBase64': imageBase64,
      'status': status,

      'requesterId': requesterId,
      'requesterName': requesterName,
      'requestedAt': requestedAt != null
          ? Timestamp.fromDate(requestedAt!)
          : null,

      'reservedByUid': reservedByUid,
      'reservedAt': reservedAt != null ? Timestamp.fromDate(reservedAt!) : null,

      'qrCodeData': qrCodeData,
      'exchangeCompleted': exchangeCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'expirationDate': Timestamp.fromDate(expirationDate),
      'pickupLocationName': pickupLocationName,
      'latitude': latitude,
      'longitude': longitude,
      'meetupTime': meetupTime != null ? Timestamp.fromDate(meetupTime!) : null,
    };
  }
}
