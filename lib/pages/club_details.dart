import 'package:flutter/material.dart';
import '../models/club.dart';

class ClubDetailsPage extends StatelessWidget {
  final Club club;
  const ClubDetailsPage({Key? key, required this.club}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 1, 18, 48),
      appBar: AppBar(
        title: Text(club.name),
        backgroundColor: const Color.fromARGB(255, 1, 18, 48),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white), // <- back arrow
    foregroundColor: Colors.white, // <- back text
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  club.logo,
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/placeholder.png', // fallback image
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              club.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              club.category,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              club.description,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Main Leads:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            ...club.mainLeads.map((lead) => Text(
                  '- ${lead['name']} (${lead['email']})',
                  style: const TextStyle(color: Colors.white70),
                )),
            const SizedBox(height: 16),
            Text(
              'Contact: ${club.contactEmail}',
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              'Instagram: ${club.instagramHandle}',
              style: const TextStyle(color: Colors.white70),
            ),
            if (club.subClubs.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Sub-Clubs:',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              ...club.subClubs.map((subClub) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '- ${subClub['name']}: ${subClub['description']}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}

// // lib/screens/club_details_page.dart
// import 'package:flutter/material.dart';
// import '../models/club.dart';

// class ClubDetailsPage extends StatelessWidget {
//   final Club club;

//   const ClubDetailsPage({super.key, required this.club});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF121417),
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF121417),
//         elevation: 0,
//         title: Text(
//           club.name,
//           style: const TextStyle(color: Colors.white),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Logo
//             Center(
//               child: CircleAvatar(
//                 backgroundImage: AssetImage(club.logo),
//                 radius: 50,
//               ),
//             ),
//             const SizedBox(height: 16),

//             // Description
//             Text(
//               club.description,
//               style: const TextStyle(color: Colors.white70, fontSize: 16),
//             ),
//             const SizedBox(height: 16),

//             // Leads
//             const Text(
//               "Main Leads",
//               style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             ...club.mainLeads.map((lead) => ListTile(
//                   leading: const Icon(Icons.person, color: Colors.white70),
//                   title: Text(
//                     lead['name'] ?? "",
//                     style: const TextStyle(color: Colors.white),
//                   ),
//                   subtitle: Text(
//                     lead['email'] ?? "",
//                     style: const TextStyle(color: Colors.white70),
//                   ),
//                 )),

//             const SizedBox(height: 16),

//             // SubClubs
//             if (club.subClubs.isNotEmpty) ...[
//               const Text(
//                 "Sub Clubs",
//                 style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 8),
//               Column(
//                 children: club.subClubs.map((sub) {
//                   return Card(
//                     color: const Color(0xFF1C1F26),
//                     margin: const EdgeInsets.symmetric(vertical: 6),
//                     child: ListTile(
//                       title: Text(
//                         sub['name'] ?? "",
//                         style: const TextStyle(color: Colors.white),
//                       ),
//                       subtitle: Text(
//                         sub['description'] ?? "",
//                         style: const TextStyle(color: Colors.white70),
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               )
//             ],

//             const SizedBox(height: 16),

//             // Contact
//             const Text(
//               "Contact",
//               style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             ListTile(
//               leading: const Icon(Icons.email, color: Colors.white70),
//               title: Text(club.contactEmail, style: const TextStyle(color: Colors.white)),
//             ),
//             ListTile(
//               leading: const Icon(Icons.camera_alt, color: Colors.white70),
//               title: Text(club.instagramHandle, style: const TextStyle(color: Colors.white)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
