import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilePage extends StatefulWidget {
  final String userId; // <-- Pass the logged-in user's ID
  const ProfilePage({super.key, required this.userId});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        setState(() {
          _currentUser = snapshot.data();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 1, 18, 48),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 2, 27, 63),
        title: const Text(
          'Profile',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: _currentUser == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading profile...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Info Card
                  Card(
                    color: const Color.fromARGB(255, 3, 32, 82),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.blue,
                                radius: 30,
                                child: Text(
                                  _currentUser!['name']
                                          ?.toString()
                                          .substring(0, 1) ??
                                      'U',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _currentUser!['name']?.toString() ??
                                          'No Name',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Batch: ${_currentUser!['batch']?.toString() ?? 'Not Specified'}',
                                      style: const TextStyle(
                                          color: Colors.grey, fontSize: 16),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Interests
                          const Text(
                            'Interests',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          if (_currentUser!['interests'] == null ||
                              (_currentUser!['interests'] as List).isEmpty)
                            const Text(
                              'No interests added',
                              style: TextStyle(color: Colors.grey),
                            )
                          else
                            Wrap(
                              spacing: 8,
                              children: (_currentUser!['interests'] as List)
                                  .map((interest) => Chip(
                                        label: Text(interest.toString(),
                                            style: const TextStyle(
                                                color: Colors.white)),
                                        backgroundColor: const Color.fromARGB(137, 2, 29, 78),
                                      ))
                                  .toList(),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Timetable Section
                  const Text(
                    'Timetable',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (_currentUser!['timetable'] == null ||
                      (_currentUser!['timetable'] as Map).isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 1, 18, 48),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          'No timetable added',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ),
                    )
                  else
                    Card(
                      color: const Color.fromARGB(255, 1, 18, 48),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: (_currentUser!['timetable'] as Map)
                              .entries
                              .map((entry) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 80,
                                          child: Text(
                                            entry.key.toString(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Text(
                                            entry.value.toString(),
                                            style: const TextStyle(
                                                color: Colors.grey),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ))
                              .toList(),
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),

                  // RSVP Events Section
                  const Text(
                    'My RSVPs',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (_currentUser!['rsvpEvents'] == null ||
                      (_currentUser!['rsvpEvents'] as List).isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 3, 32, 82),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          'No events RSVPed yet',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ),
                    )
                  else
                    Column(
                      children: (_currentUser!['rsvpEvents'] as List)
                          .map((eventId) => FutureBuilder<DocumentSnapshot>(
                                future: FirebaseFirestore.instance
                                    .collection('events')
                                    .doc(eventId.toString())
                                    .get(),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) return const SizedBox();
                                  final eventData = snapshot.data!.data()
                                      as Map<String, dynamic>?;
                                  if (eventData == null) return const SizedBox();
                                  return Card(
                                    color: const Color.fromARGB(178, 3, 27, 69),
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      leading: const Icon(Icons.event,
                                          color: Colors.green),
                                      title: Text(
                                        eventData['title'] ?? 'Event',
                                        style: const TextStyle(
                                            color: Colors.white),
                                      ),
                                      subtitle: Text(
                                        eventData['clubName'] ?? 'Club',
                                        style: const TextStyle(
                                            color: Colors.grey),
                                      ),
                                      trailing: const Icon(Icons.check_circle,
                                          color: Colors.green),
                                    ),
                                  );
                                },
                              ))



                          .toList(),
                    ),
                    SizedBox(height: 20),
                 // Friends Section
                  Text(
                    'Friends',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  
                  if (_currentUser!['friends'] == null || (_currentUser!['friends'] as List).isEmpty)
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Color(0xFF1E2125),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          'No friends added yet',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ),
                    )
                  else
                    Card(
                      color: Color.fromARGB(255, 1, 29, 65),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: (_currentUser!['friends'] as List).map((friendId) => FutureBuilder<DocumentSnapshot>(
                            future: FirebaseFirestore.instance.collection('users').doc(friendId.toString()).get(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) return SizedBox();
                              final friendData = snapshot.data!.data() as Map<String, dynamic>?;
                              if (friendData == null) return SizedBox();
                              
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blue,
                                  child: Text(
                                    friendData['name']?.toString().substring(0, 1) ?? 'F',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                                title: Text(
                                  friendData['name']?.toString() ?? 'Friend',
                                  style: TextStyle(color: Colors.white),
                                ),
                                subtitle: Text(
                                  'Batch: ${friendData['batch']?.toString() ?? 'Unknown'}',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              );
                            },
                          )).toList(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class ProfilePage extends StatefulWidget {
//   final String userId; // <-- Pass the logged-in user's ID
//   const ProfilePage({super.key, required this.userId});

//   @override
//   _ProfilePageState createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   Map<String, dynamic>? _currentUser;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }

//   void _loadUserData() {
//     FirebaseFirestore.instance
//         .collection('users')
//         .doc(widget.userId)
//         .snapshots()
//         .listen((snapshot) {
//       if (snapshot.exists) {
//         setState(() {
//           _currentUser = snapshot.data();
//         });
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color.fromARGB(255, 1, 18, 48),
//       appBar: AppBar(
//         backgroundColor: const Color.fromARGB(255, 2, 27, 63),
//         title: const Text(
//           'Profile',
//           style: TextStyle(color: Colors.white),
//         ),
//       ),
//       body: _currentUser == null
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: const [
//                   CircularProgressIndicator(),
//                   SizedBox(height: 16),
//                   Text(
//                     'Loading profile...',
//                     style: TextStyle(color: Colors.white),
//                   ),
//                 ],
//               ),
//             )
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // User Info Card
//                   Card(
//                     color: const Color.fromARGB(255, 3, 32, 82),
//                     child: Padding(
//                       padding: const EdgeInsets.all(16),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               CircleAvatar(
//                                 backgroundColor: Colors.blue,
//                                 radius: 30,
//                                 child: Text(
//                                   _currentUser!['name']
//                                           ?.toString()
//                                           .substring(0, 1) ??
//                                       'U',
//                                   style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 20,
//                                       fontWeight: FontWeight.bold),
//                                 ),
//                               ),
//                               const SizedBox(width: 16),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       _currentUser!['name']?.toString() ??
//                                           'No Name',
//                                       style: const TextStyle(
//                                           color: Colors.white,
//                                           fontSize: 24,
//                                           fontWeight: FontWeight.bold),
//                                     ),
//                                     const SizedBox(height: 4),
//                                     Text(
//                                       'Batch: ${_currentUser!['batch']?.toString() ?? 'Not Specified'}',
//                                       style: const TextStyle(
//                                           color: Colors.grey, fontSize: 16),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 16),

//                           // Interests
//                           const Text(
//                             'Interests',
//                             style: TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold),
//                           ),
//                           const SizedBox(height: 8),
//                           if (_currentUser!['interests'] == null ||
//                               (_currentUser!['interests'] as List).isEmpty)
//                             const Text(
//                               'No interests added',
//                               style: TextStyle(color: Colors.grey),
//                             )
//                           else
//                             Wrap(
//                               spacing: 8,
//                               children: (_currentUser!['interests'] as List)
//                                   .map((interest) => Chip(
//                                         label: Text(interest.toString(),
//                                             style: const TextStyle(
//                                                 color: Colors.white)),
//                                         backgroundColor: Colors.blue,
//                                       ))
//                                   .toList(),
//                             ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   // Timetable Section
//                   const Text(
//                     'Timetable',
//                     style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 12),
//                   if (_currentUser!['timetable'] == null ||
//                       (_currentUser!['timetable'] as Map).isEmpty)
//                     Container(
//                       padding: const EdgeInsets.all(20),
//                       decoration: BoxDecoration(
//                         color: const Color.fromARGB(255, 1, 18, 48),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: const Center(
//                         child: Text(
//                           'No timetable added',
//                           style: TextStyle(color: Colors.grey, fontSize: 16),
//                         ),
//                       ),
//                     )
//                   else
//                     Card(
//                       color: const Color.fromARGB(255, 1, 18, 48),
//                       child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Column(
//                           children: (_currentUser!['timetable'] as Map)
//                               .entries
//                               .map((entry) => Padding(
//                                     padding: const EdgeInsets.symmetric(
//                                         vertical: 8),
//                                     child: Row(
//                                       children: [
//                                         SizedBox(
//                                           width: 80,
//                                           child: Text(
//                                             entry.key.toString(),
//                                             style: const TextStyle(
//                                               color: Colors.white,
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                           ),
//                                         ),
//                                         const SizedBox(width: 16),
//                                         Expanded(
//                                           child: Text(
//                                             entry.value.toString(),
//                                             style: const TextStyle(
//                                                 color: Colors.grey),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ))
//                               .toList(),
//                         ),
//                       ),
//                     ),

//                   const SizedBox(height: 20),

//                   // RSVP Events Section
//                   const Text(
//                     'My RSVPs',
//                     style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 12),
//                   if (_currentUser!['rsvpEvents'] == null ||
//                       (_currentUser!['rsvpEvents'] as List).isEmpty)
//                     Container(
//                       padding: const EdgeInsets.all(20),
//                       decoration: BoxDecoration(
//                         color: const Color.fromARGB(255, 3, 32, 82),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: const Center(
//                         child: Text(
//                           'No events RSVPed yet',
//                           style: TextStyle(color: Colors.grey, fontSize: 16),
//                         ),
//                       ),
//                     )
//                   else
//                     Column(
//                       children: (_currentUser!['rsvpEvents'] as List)
//                           .map((eventId) => FutureBuilder<DocumentSnapshot>(
//                                 future: FirebaseFirestore.instance
//                                     .collection('events')
//                                     .doc(eventId.toString())
//                                     .get(),
//                                 builder: (context, snapshot) {
//                                   if (!snapshot.hasData) return const SizedBox();
//                                   final eventData = snapshot.data!.data()
//                                       as Map<String, dynamic>?;
//                                   if (eventData == null) return const SizedBox();
//                                   return Card(
//                                     color: const Color.fromARGB(178, 3, 27, 69),
//                                     margin: const EdgeInsets.only(bottom: 8),
//                                     child: ListTile(
//                                       leading: const Icon(Icons.event,
//                                           color: Colors.green),
//                                       title: Text(
//                                         eventData['title'] ?? 'Event',
//                                         style: const TextStyle(
//                                             color: Colors.white),
//                                       ),
//                                       subtitle: Text(
//                                         eventData['clubName'] ?? 'Club',
//                                         style: const TextStyle(
//                                             color: Colors.grey),
//                                       ),
//                                       trailing: const Icon(Icons.check_circle,
//                                           color: Colors.green),
//                                     ),
//                                   );
//                                 },
//                               ))
//                           .toList(),
//                     ),
//                 ],
//               ),
//             ),
//     );
//   }
// }
