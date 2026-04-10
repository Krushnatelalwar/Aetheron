enum ComplaintStatus { pending, inProgress, resolved, rejected }

class ComplaintModel {
  final String id;
  final String userId;
  final String category;
  final String description;
  final double latitude;
  final double longitude;
  final String address;
  final String? photoUrl;
  final DateTime createdAt;
  final ComplaintStatus status;

  ComplaintModel({
    required this.id,
    required this.userId,
    required this.category,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.address,
    this.photoUrl,
    required this.createdAt,
    this.status = ComplaintStatus.pending,
  });
}
