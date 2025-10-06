import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/club.dart';
import '../models/event.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ------------------ GET CLUBS ------------------
  Future<List<Club>> getClubs() async {
    final snapshot = await _db.collection('clubs').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();

      return Club(
        id: data['id'],
        name: data['name'],
        category: data['category'],
        description: data['description'],
        logo: data['logo'],
        mainLeads: (data['mainLeads'] as List<dynamic>)
            .map((e) => Map<String, String>.from(e as Map))
            .toList(),
        subClubs: (data['subClubs'] as List<dynamic>)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        contactEmail: data['contactEmail'],
        instagramHandle: data['instagramHandle'],
      );
    }).toList();
  }

  // ------------------ TOGGLE RSVP ------------------
  Future<void> toggleRSVP(String userId, String eventId) async {
    final docRef = _db.collection('users').doc(userId);
    final doc = await docRef.get();

    List rsvpEvents = doc.data()?['rsvpEvents'] ?? [];

    if (rsvpEvents.contains(eventId)) {
      rsvpEvents.remove(eventId);
    } else {
      rsvpEvents.add(eventId);
    }

    await docRef.update({'rsvpEvents': rsvpEvents});
  }

  // ------------------ GET EVENTS ------------------
  Future<List<Event>> getEvents() async {
    final snapshot = await _db.collection('events').get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      // Robust date parsing
      DateTime parsedDate;
      final rawDate = data['dateTime'];
      if (rawDate is Timestamp) {
        parsedDate = rawDate.toDate();
      } else if (rawDate is String) {
        parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
      } else {
        parsedDate = DateTime.now(); // fallback
      }

      return Event(
        id: data['id'],
        title: data['title'],
        clubName: data['clubName'],
        subClubName: data['subClubName'],
        tags: Set<String>.from(data['tags']),
        dateTime: parsedDate,
        place: data['place'],
        attendees: List<String>.from(data['attendees']),
        description: data['description'] ?? '',
        image: data['image'] ?? '',
        isRsvp: false,
      );
    }).toList();
  }
}
