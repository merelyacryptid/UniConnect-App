import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  final String currentUserId;
  const HomeScreen({super.key, required this.currentUserId});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _events = [];
  List<String> _rsvpedEvents = [];
  StreamSubscription? _eventsSubscription;
  StreamSubscription? _userSubscription;

  @override
  void initState() {
    super.initState();
    _loadEventsFromFirebase();
    _loadRSVPedEvents();
  }

  @override
  void dispose() {
    _eventsSubscription?.cancel();
    _userSubscription?.cancel();
    super.dispose();
  }

  void _loadEventsFromFirebase() {
    _eventsSubscription?.cancel();
    _eventsSubscription =
        FirebaseFirestore.instance.collection('events').snapshots().listen((snapshot) {
      setState(() {
        _events = snapshot.docs.map((doc) {
          final data = doc.data();
          DateTime eventDate;
          try {
            eventDate = DateTime.parse(data['dateTime'] ?? '2025-01-01');
          } catch (e) {
            eventDate = DateTime.now();
          }

          String formattedDate =
              '${eventDate.day}/${eventDate.month}/${eventDate.year} • ${eventDate.hour}:${eventDate.minute.toString().padLeft(2, '0')}';

          return {
            'id': doc.id,
            'title': data['title'] ?? 'No Title',
            'date': formattedDate,
            'clubName': data['clubName'] ?? 'No Club',
            'place': data['place'] ?? 'No Location',
            'description': data['description'] ?? '',
            'image': data['image'] ??
                'https://via.placeholder.com/400x200/011230/FFFFFF?text=Event+Image',
            'rawDate': eventDate,
            'isRSVPed': false,
          };
        }).toList();

        _updateRSVPStatus();
        _events.sort((a, b) => a['rawDate'].compareTo(b['rawDate']));
      });
    });
  }

  void _loadRSVPedEvents() {
    _userSubscription?.cancel();
    _userSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.currentUserId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        final userData = snapshot.data()!;
        final newRsvpList = List<String>.from(userData['rsvpEvents'] ?? []);
        setState(() {
          _rsvpedEvents = newRsvpList;
          _updateRSVPStatus();
        });
      }
    });
  }

  void _updateRSVPStatus() {
    for (var event in _events) {
      event['isRSVPed'] = _rsvpedEvents.contains(event['id']);
    }
  }

  void _handleRSVP(String eventId, bool isRSVPed) async {
    final newRsvpList = List<String>.from(_rsvpedEvents);

    if (isRSVPed) {
      newRsvpList.remove(eventId);
    } else {
      newRsvpList.add(eventId);
    }

    setState(() {
      _rsvpedEvents = newRsvpList;
      _updateRSVPStatus();
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.currentUserId)
          .update({'rsvpEvents': newRsvpList});
    } catch (e) {
      print('Error updating RSVP: $e');
    }
  }

  List<Map<String, dynamic>> get _rsvpedEventsList =>
      _events.where((event) => event['isRSVPed']).toList();

  List<Map<String, dynamic>> get _nonRsvpedEvents =>
      _events.where((event) => !event['isRSVPed']).toList();

  @override
  Widget build(BuildContext context) {
    const mainBg = Color.fromARGB(255, 1, 18, 48);
    return Scaffold(
      backgroundColor: mainBg,
      appBar: AppBar(
        backgroundColor: mainBg,
        elevation: 0,
        title: const Text(
          'Home',
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.indigo[900],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome to IIIT Kottayam! 🎉',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_events.length} upcoming events • ${_rsvpedEventsList.length} RSVPed',
                    style: TextStyle(color: Colors.grey[300], fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Events for You Section
            const Text(
              'Events for You',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_nonRsvpedEvents.isEmpty)
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.indigo[800],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: const [
                    Icon(Icons.event_available, size: 60, color: Colors.greenAccent),
                    SizedBox(height: 16),
                    Text('All events RSVPed! 🎯',
                        style: TextStyle(color: Colors.greenAccent, fontSize: 18)),
                  ],
                ),
              )
            else
              Column(
                children: _nonRsvpedEvents.map((event) => _buildEventCard(event, false)).toList(),
              ),
            const SizedBox(height: 32),

            if (_rsvpedEventsList.isNotEmpty) ...[
              const Text(
                'Your RSVPs ✅',
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Column(
                children: _rsvpedEventsList.map((event) => _buildEventCard(event, true)).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event, bool isRSVPed) {
    const mainBg = Color.fromARGB(255, 1, 18, 48);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.indigo[800],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isRSVPed ? Colors.green : Colors.transparent, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event Image
          Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
              image: DecorationImage(image: NetworkImage(event['image']), fit: BoxFit.cover),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.topLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isRSVPed ? Colors.green[700] : Colors.blueGrey[700],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(event['clubName'],
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event['title'],
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(event['date'], style: TextStyle(color: Colors.grey[300], fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(event['place'], style: TextStyle(color: Colors.grey[300], fontSize: 14)),
                  ],
                ),
                if (event['description'] != null && event['description'].isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(event['description'],
                      style: TextStyle(color: Colors.grey[400], fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                  
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 120,
                      child: ElevatedButton(
                        onPressed: () => _handleRSVP(event['id'], isRSVPed),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isRSVPed ? Colors.red[700] : Colors.green[700],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(isRSVPed ? Icons.close : Icons.check, size: 16, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(isRSVPed ? 'Cancel' : 'RSVP',
                                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
