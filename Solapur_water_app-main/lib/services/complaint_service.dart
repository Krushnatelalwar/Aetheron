import 'package:flutter/material.dart';
import '../models/complaint_model.dart';

class ComplaintService extends ChangeNotifier {
  final List<ComplaintModel> _complaints = [
    // Mock initial data
    ComplaintModel(
      id: '1042',
      userId: 'user_1',
      category: 'Leakage',
      description: 'Major pipe burst near main square.',
      latitude: 17.6599,
      longitude: 75.9064,
      address: 'Ward 12, Main Square',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      status: ComplaintStatus.pending,
    ),
    ComplaintModel(
      id: '1043',
      userId: 'user_2',
      category: 'No Supply',
      description: 'No water supply since morning.',
      latitude: 17.6700,
      longitude: 75.9100,
      address: 'Ward 8, Solapur High Street',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      status: ComplaintStatus.pending,
    ),
  ];

  List<ComplaintModel> get complaints => List.unmodifiable(_complaints);
  
  List<ComplaintModel> get pendingComplaints => 
      _complaints.where((c) => c.status == ComplaintStatus.pending).toList();

  void addComplaint(ComplaintModel complaint) {
    _complaints.add(complaint);
    notifyListeners();
  }

  void updateStatus(String id, ComplaintStatus status) {
    final index = _complaints.indexWhere((c) => c.id == id);
    if (index != -1) {
      final old = _complaints[index];
      _complaints[index] = ComplaintModel(
        id: old.id,
        userId: old.userId,
        category: old.category,
        description: old.description,
        latitude: old.latitude,
        longitude: old.longitude,
        address: old.address,
        photoUrl: old.photoUrl,
        createdAt: old.createdAt,
        status: status,
      );
      notifyListeners();
    }
  }

  void deleteComplaint(String id) {
    _complaints.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
