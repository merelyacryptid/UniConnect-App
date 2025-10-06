import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarPage extends StatefulWidget {
  final String userId; // ✅ Logged-in user ID passed from HomeScreen
  const CalendarPage({Key? key, required this.userId}) : super(key: key);

  @override
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Map<String, dynamic>>> _eventsMap = {};
  List<String> _rsvpedEventIds = [];
  StreamSubscription? _userSubscription;
  StreamSubscription? _eventsSubscription;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadRSVPedEvents();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    _eventsSubscription?.cancel();
    super.dispose();
  }

  void _loadRSVPedEvents() {
  _userSubscription?.cancel();

  final userId = widget.userId; // ✅ use the ID passed from HomePage

  _userSubscription = FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .snapshots()
      .listen((userSnapshot) {
    if (userSnapshot.exists) {
      final userData = userSnapshot.data()!;
      final newRsvpIds = List<String>.from(userData['rsvpEvents'] ?? []);

      print('🔄 Calendar: RSVP list updated - ${newRsvpIds.length} events');

      setState(() {
        _rsvpedEventIds = newRsvpIds;
      });

      _loadRSVPedEventsDetails();
    }
  }, onError: (error) {
    print('❌ Calendar: Error loading RSVPs: $error');
  });
}

  void _loadRSVPedEventsDetails() {
    _eventsSubscription?.cancel();

    if (_rsvpedEventIds.isEmpty) {
      setState(() => _eventsMap = {});
      return;
    }

    _eventsSubscription = FirebaseFirestore.instance
        .collection('events')
        .where(FieldPath.documentId, whereIn: _rsvpedEventIds)
        .snapshots()
        .listen((snapshot) {
      final newEventsMap = <DateTime, List<Map<String, dynamic>>>{};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        DateTime eventDate =
            DateTime.parse(data['dateTime'] ?? DateTime.now().toIso8601String());
        eventDate = DateTime(eventDate.year, eventDate.month, eventDate.day);

        newEventsMap[eventDate] ??= [];
        newEventsMap[eventDate]!.add({
          'id': doc.id,
          'title': data['title'] ?? 'No Title',
          'clubName': data['clubName'] ?? 'No Club',
          'place': data['place'] ?? 'No Location',
          'time': data['dateTime'] != null
              ? '${DateTime.parse(data['dateTime']).hour}:${DateTime.parse(data['dateTime']).minute.toString().padLeft(2, '0')}'
              : 'All Day',
          'image':
              data['image'] ?? 'https://via.placeholder.com/400x200/1E2125/FFFFFF?text=Event+Image',
        });
      }

      setState(() => _eventsMap = newEventsMap);
    }, onError: (error) {
      print('❌ Calendar: Error loading events: $error');
    });
  }

  List<Map<String, dynamic>> _getEventsForDay(DateTime day) {
  return _eventsMap.entries
      .firstWhere(
        (entry) => isSameDay(entry.key, day),
        orElse: () => MapEntry(day, []),
      )
      .value;
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 1, 18, 48),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(163, 2, 26, 68),
        title: const Text('My Calendar', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Your RSVPed Events Calendar',
                    style: TextStyle(
                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_rsvpedEventIds.length} RSVPed events • ${_eventsMap.length} days with events',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),

            // Calendar
            Card(
              color: const Color.fromARGB(171, 2, 26, 67),
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TableCalendar(
                  firstDay: DateTime.utc(2024, 1, 1),
                  lastDay: DateTime.utc(2026, 12, 31),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  },
                  onPageChanged: (focusedDay) => _focusedDay = focusedDay,
                  calendarFormat: _calendarFormat,
                  onFormatChanged: (format) => setState(() => _calendarFormat = format),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle:
                        TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    leftChevronIcon: Icon(Icons.chevron_left, color: Colors.white),
                    rightChevronIcon: Icon(Icons.chevron_right, color: Colors.white),
                  ),
                  daysOfWeekStyle: const DaysOfWeekStyle(
                    weekdayStyle: TextStyle(color: Colors.white70),
                    weekendStyle: TextStyle(color: Colors.white70),
                  ),
                  calendarStyle: CalendarStyle(
                    defaultTextStyle: const TextStyle(color: Colors.white),
                    weekendTextStyle: const TextStyle(color: Colors.white),
                    selectedTextStyle:
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    todayTextStyle:
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    todayDecoration:
                        BoxDecoration(color: Colors.blue.withOpacity(0.3), shape: BoxShape.circle),
                    selectedDecoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                    markerDecoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                    markerSize: 6,
                    markersAutoAligned: true,
                    canMarkersOverflow: false,
                  ),
                  eventLoader: _getEventsForDay,
                ),
              ),
            ),

            // Events for selected day
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedDay != null
                        ? 'Your RSVPs on ${_selectedDay!.day}/${_selectedDay!.month}/${_selectedDay!.year}'
                        : 'Select a date to see your RSVPs',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildEventList(),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildEventList() {
    final events = _selectedDay != null ? _getEventsForDay(_selectedDay!) : [];

    if (events.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(color: const Color.fromARGB(255, 3, 29, 72), borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: const [
            Icon(Icons.event_busy, size: 50, color: Colors.grey),
            SizedBox(height: 12),
            Text('No RSVPed events on this day',
                style: TextStyle(color: Colors.grey, fontSize: 16), textAlign: TextAlign.center),
            SizedBox(height: 8),
            Text('RSVP to events from the Home page!',
                style: TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      );
    }

    return Column(
      children: events
          .map((event) => Card(
                color: const Color.fromARGB(255, 1, 18, 48),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check, color: Colors.white, size: 20),
                  ),
                  title: Text(event['title'],
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('🏛️ ${event['clubName']}',
                          style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      Text('⏰ ${event['time']}',
                          style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      Text('📍 ${event['place']}',
                          style: TextStyle(color: Colors.blue[300], fontSize: 12)),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, color: Colors.green, size: 16),
                ),
              ))
          .toList(),
    );
  }
}
