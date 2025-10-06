
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/event.dart';
import '../services/firebase_service.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedClub;
  DateTimeRange? _selectedDateRange;
  FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // Date Range Picker
  Future<void> _pickDateRange(BuildContext context) async {
    final initialDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now().add(const Duration(days: 30)),
    );

    final newRange = await showDateRangePicker(
      context: context,
      initialDateRange: _selectedDateRange ?? initialDateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blueAccent,
              surface: Color(0xFF0D1B2A), // dark blue
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (newRange != null) {
      setState(() => _selectedDateRange = newRange);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firebaseService = FirebaseService();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21), // dark navy background
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B263B), // darker navy
        title: const Text('Events', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 3,
      ),
      body: FutureBuilder<List<Event>>(
        future: firebaseService.getEvents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.redAccent),
              ),
            );
          }

          final events = snapshot.data ?? [];
          final clubs = events.map((e) => e.clubName).toSet().toList();

          // 🔍 Filter logic
          final filteredEvents = events.where((event) {
            final matchesClub =
                _selectedClub == null || event.clubName == _selectedClub;

            final matchesSearch = _searchController.text.isEmpty ||
                event.title
                    .toLowerCase()
                    .contains(_searchController.text.toLowerCase()) ||
                event.description
                    .toLowerCase()
                    .contains(_searchController.text.toLowerCase()) ||
                event.clubName
                    .toLowerCase()
                    .contains(_searchController.text.toLowerCase());

            bool matchesDate = true;
            if (_selectedDateRange != null && event.dateTime != null) {
              matchesDate = event.dateTime!.isAfter(_selectedDateRange!.start) &&
                  event.dateTime!.isBefore(_selectedDateRange!.end);
            }

            return matchesClub && matchesSearch && matchesDate;
          }).toList();

          return GestureDetector(
            // tap outside search to unfocus keyboard
            onTap: () => FocusScope.of(context).unfocus(),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔍 Search Bar (fixed focus issue)
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B263B), // navy blue box
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blueGrey.shade700),
                    ),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      style: const TextStyle(color: Colors.white),
                      cursorColor: Colors.blueAccent,
                      decoration: const InputDecoration(
                        hintText: 'Search events...',
                        hintStyle: TextStyle(color: Colors.white60),
                        prefixIcon: Icon(Icons.search, color: Colors.blueAccent),
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      onChanged: (value) {
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 🏷 Club Filter Chips
                  Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16.0),
  child: Wrap(
    spacing: 8.0, // horizontal space between chips
    runSpacing: 4.0, // vertical space between lines
    children: clubs.map((club) {
      final isSelected = _selectedClub == club;
      return ChoiceChip(
        label: Text(club),
        selected: isSelected,
        selectedColor: Colors.blueAccent,
        backgroundColor: const Color(0xFF1B263B),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
        ),
        onSelected: (selected) {
          setState(() {
            _selectedClub = isSelected ? null : club;
          });
        },
      );
    }).toList(),
  ),
)

,
                  const SizedBox(height: 12),

                  // 📅 Date Filter Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _pickDateRange(context),
                        icon: const Icon(Icons.date_range, color: Colors.white),
                        label: Text(
                          _selectedDateRange == null
                              ? "Filter by Date"
                              : "${DateFormat('MMM d').format(_selectedDateRange!.start)} - ${DateFormat('MMM d').format(_selectedDateRange!.end)}",
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      if (_selectedDateRange != null)
                        TextButton(
                          onPressed: () =>
                              setState(() => _selectedDateRange = null),
                          child: const Text("Clear",
                              style: TextStyle(color: Colors.redAccent)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // 🧾 Event List
                  Expanded(
                    child: filteredEvents.isEmpty
                        ? const Center(
                            child: Text('No events found',
                                style: TextStyle(color: Colors.white70)))
                        : ListView.builder(
                            itemCount: filteredEvents.length,
                            itemBuilder: (context, index) {
                              final event = filteredEvents[index];
                              return Card(
                                color: const Color(0xFF1B263B),
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 6),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                elevation: 4,
                                child: ListTile(
                                  title: Text(
                                    event.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white),
                                  ),
                                  subtitle: Text(
                                    '${event.description}\nOrganized by ${event.clubName}',
                                    style: const TextStyle(
                                        color: Colors.white70, height: 1.3),
                                  ),
                                  isThreeLine: true,
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      '${event.image}',
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        // 🖼 fallback image
                                        return Image.asset(
                                          'assets/placeholder.jpg',
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../models/event.dart';
// import '../services/firebase_service.dart';

// class EventsPage extends StatefulWidget {
//   const EventsPage({super.key});

//   @override
//   State<EventsPage> createState() => _EventsPageState();
// }

// class _EventsPageState extends State<EventsPage> {
//   final TextEditingController _searchController = TextEditingController();
//   String? _selectedClub;
//   DateTimeRange? _selectedDateRange;
//   FocusNode _searchFocusNode = FocusNode();

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _searchFocusNode.dispose();
//     super.dispose();
//   }

//   // Date Range Picker
//   Future<void> _pickDateRange(BuildContext context) async {
//     final initialDateRange = DateTimeRange(
//       start: DateTime.now().subtract(const Duration(days: 30)),
//       end: DateTime.now().add(const Duration(days: 30)),
//     );

//     final newRange = await showDateRangePicker(
//       context: context,
//       initialDateRange: _selectedDateRange ?? initialDateRange,
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2030),
//       builder: (context, child) {
//         return Theme(
//           data: ThemeData.dark().copyWith(
//             colorScheme: const ColorScheme.dark(
//               primary: Colors.blueAccent,
//               surface: Color(0xFF0D1B2A), // dark blue
//               onSurface: Colors.white,
//             ),
//           ),
//           child: child!,
//         );
//       },
//     );

//     if (newRange != null) {
//       setState(() => _selectedDateRange = newRange);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final firebaseService = FirebaseService();

//     return Scaffold(
//       backgroundColor: const Color(0xFF0A0E21), // dark navy background
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF1B263B), // darker navy
//         title: const Text('Events', style: TextStyle(color: Colors.white)),
//         centerTitle: true,
//         elevation: 3,
//       ),
//       body: FutureBuilder<List<Event>>(
//         future: firebaseService.getEvents(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(
//               child: CircularProgressIndicator(color: Colors.blueAccent),
//             );
//           }
//           if (snapshot.hasError) {
//             return Center(
//               child: Text(
//                 "Error: ${snapshot.error}",
//                 style: const TextStyle(color: Colors.redAccent),
//               ),
//             );
//           }

//           final events = snapshot.data ?? [];
//           final clubs = events.map((e) => e.clubName).toSet().toList();

//           // 🔍 Filter logic
//           final filteredEvents = events.where((event) {
//             final matchesClub =
//                 _selectedClub == null || event.clubName == _selectedClub;

//             final matchesSearch = _searchController.text.isEmpty ||
//                 event.title
//                     .toLowerCase()
//                     .contains(_searchController.text.toLowerCase()) ||
//                 event.description
//                     .toLowerCase()
//                     .contains(_searchController.text.toLowerCase()) ||
//                 event.clubName
//                     .toLowerCase()
//                     .contains(_searchController.text.toLowerCase());

//             bool matchesDate = true;
//             if (_selectedDateRange != null && event.dateTime != null) {
//               matchesDate = event.dateTime!.isAfter(_selectedDateRange!.start) &&
//                   event.dateTime!.isBefore(_selectedDateRange!.end);
//             }

//             return matchesClub && matchesSearch && matchesDate;
//           }).toList();

//           return GestureDetector(
//             // tap outside search to unfocus keyboard
//             onTap: () => FocusScope.of(context).unfocus(),
//             child: Padding(
//               padding: const EdgeInsets.all(12.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // 🔍 Search Bar (fixed focus issue)
//                   Container(
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF1B263B), // navy blue box
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(color: Colors.blueGrey.shade700),
//                     ),
//                     child: TextField(
//                       controller: _searchController,
//                       focusNode: _searchFocusNode,
//                       style: const TextStyle(color: Colors.white),
//                       cursorColor: Colors.blueAccent,
//                       decoration: const InputDecoration(
//                         hintText: 'Search events...',
//                         hintStyle: TextStyle(color: Colors.white60),
//                         prefixIcon: Icon(Icons.search, color: Colors.blueAccent),
//                         border: InputBorder.none,
//                         contentPadding:
//                             EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//                       ),
//                       onChanged: (value) {
//                         if (mounted) setState(() {});
//                       },
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   // 🏷 Club Filter Chips
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: Row(
//                       children: clubs.map((club) {
//                         final isSelected = _selectedClub == club;
//                         return Padding(
//                           padding: const EdgeInsets.only(right: 8.0),
//                           child: ChoiceChip(
//                             label: Text(club),
//                             selected: isSelected,
//                             selectedColor: Colors.blueAccent,
//                             backgroundColor: const Color(0xFF1B263B),
//                             labelStyle: TextStyle(
//                                 color: isSelected
//                                     ? Colors.white
//                                     : Colors.white70),
//                             onSelected: (selected) {
//                               setState(() {
//                                 _selectedClub = isSelected ? null : club;
//                               });
//                             },
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   // 📅 Date Filter Button
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       ElevatedButton.icon(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blueAccent,
//                           shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10)),
//                         ),
//                         onPressed: () => _pickDateRange(context),
//                         icon: const Icon(Icons.date_range, color: Colors.white),
//                         label: Text(
//                           _selectedDateRange == null
//                               ? "Filter by Date"
//                               : "${DateFormat('MMM d').format(_selectedDateRange!.start)} - ${DateFormat('MMM d').format(_selectedDateRange!.end)}",
//                           style: const TextStyle(color: Colors.white),
//                         ),
//                       ),
//                       if (_selectedDateRange != null)
//                         TextButton(
//                           onPressed: () =>
//                               setState(() => _selectedDateRange = null),
//                           child: const Text("Clear",
//                               style: TextStyle(color: Colors.redAccent)),
//                         ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),

//                   // 🧾 Event List
//                   Expanded(
//                     child: filteredEvents.isEmpty
//                         ? const Center(
//                             child: Text('No events found',
//                                 style: TextStyle(color: Colors.white70)))
//                         : ListView.builder(
//                             itemCount: filteredEvents.length,
//                             itemBuilder: (context, index) {
//                               final event = filteredEvents[index];
//                               return Card(
//                                 color: const Color(0xFF1B263B),
//                                 margin: const EdgeInsets.symmetric(
//                                     horizontal: 4, vertical: 6),
//                                 shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(12)),
//                                 elevation: 4,
//                                 child: ListTile(
//                                   title: Text(
//                                     event.title,
//                                     style: const TextStyle(
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.white),
//                                   ),
//                                   subtitle: Text(
//                                     '${event.description}\nOrganized by ${event.clubName}',
//                                     style: const TextStyle(
//                                         color: Colors.white70, height: 1.3),
//                                   ),
//                                   isThreeLine: true,
//                                   leading: ClipRRect(
//                                     borderRadius: BorderRadius.circular(8),
//                                     child: Image.asset(
//                                       '${event.image}',
//                                       width: 50,
//                                       height: 50,
//                                       fit: BoxFit.cover,
//                                       errorBuilder: (context, error, stackTrace) {
//                                         // 🖼 fallback image
//                                         return Image.asset(
//                                           'assets/placeholder.png',
//                                           width: 50,
//                                           height: 50,
//                                           fit: BoxFit.cover,
//                                         );
//                                       },
//                                     ),
//                                   ),
//                                 ),
//                               );
//                             },
//                           ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }