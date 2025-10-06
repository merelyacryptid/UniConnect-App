import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class RsvpService {
  static final RsvpService _instance = RsvpService._internal();
  factory RsvpService() => _instance;
  RsvpService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final StreamController<Map<String, dynamic>?> _userController =
      StreamController<Map<String, dynamic>?>.broadcast();
  StreamSubscription? _userSubscription;

  // Stream to listen to the current user data
  Stream<Map<String, dynamic>?> get currentUserStream => _userController.stream;

  // Initialize with a userId
  void initialize(String userId) {
    _loadUserData(userId);
  }

  // Internal: load user data from Firestore
  void _loadUserData(String userId) {
    _userSubscription?.cancel();

    _userSubscription = _firestore.collection('users').doc(userId).snapshots().listen(
      (snapshot) {
        if (snapshot.exists) {
          final userData = snapshot.data()!;
          userData['id'] = snapshot.id;
          _userController.add(userData);
          print('🔄 RsvpService: Loaded user data');
        } else {
          _userController.add(null);
        }
      },
      onError: (error) {
        print('❌ RsvpService: Error loading user data: $error');
      },
    );
  }

  Future<void> toggleRSVP(String userId, String eventId, bool isCurrentlyRSVPed) async {
    final currentData = await _firestore.collection('users').doc(userId).get();
    if (!currentData.exists) return;

    final userData = currentData.data()!;
    final rsvpList = List<String>.from(userData['rsvpEvents'] ?? []);

    if (isCurrentlyRSVPed) {
      rsvpList.remove(eventId);
      print('❌ RsvpService: Removing RSVP for $eventId');
    } else {
      rsvpList.add(eventId);
      print('✅ RsvpService: Adding RSVP for $eventId');
    }

    try {
      await _firestore.collection('users').doc(userId).update({
        'rsvpEvents': rsvpList,
      });
      print('🔥 RsvpService: Firebase updated successfully');
    } catch (e) {
      print('❌ RsvpService: Error updating Firebase: $e');
    }
  }

  void dispose() {
    _userSubscription?.cancel();
    _userController.close();
  }
}
