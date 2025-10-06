import '../models/club.dart';
List<Club> mockClubs = [
  Club(
    id: 'c1',
    name: 'Wildbeats',
    category: 'Cultural',
    description: 'The premier cultural club for creative arts and performances',
    logo: 'assets/wildbeats.png',
    mainLeads: [
      {'name': 'Rahul Sharma', 'email': 'rahul@uni.com'},
      {'name': 'Priya Patel', 'email': 'priya@uni.com'},
    ],
    subClubs: [
      {
        'name': 'Dance',
        'description': 'Dance performances and workshops',
        'leads': [
          {'name': 'Anjali Nair', 'email': 'anjali@uni.com'}
        ]
      },
      {
        'name': 'Drama',
        'description': 'Theatre productions and acting workshops',
        'leads': [
          {'name': 'Vikram Joshi', 'email': 'vikram@uni.com'}
        ]
      },
      {
        'name': 'Art',
        'description': 'Painting, sketching and art exhibitions',
        'leads': [
          {'name': 'Sneha Reddy', 'email': 'sneha@uni.com'}
        ]
      },
      {
        'name': 'Music',
        'description': 'Musical performances and band events',
        'leads': [
          {'name': 'Karan Mehta', 'email': 'karan@uni.com'}
        ]
      },
      {
        'name': 'Fashion',
        'description': 'Fashion shows and design workshops',
        'leads': [
          {'name': 'Neha Singh', 'email': 'neha@uni.com'}
        ]
      },
      {
        'name': 'PR',
        'description': 'Public relations and event management',
        'leads': [
          {'name': 'Amit Kumar', 'email': 'amit@uni.com'}
        ]
      },
    ],
    contactEmail: 'wildbeats@uni.com',
    instagramHandle: '@wildbeats_uni',
  ),

  Club(
    id: 'c2',
    name: 'Beta Labs',
    category: 'Technical',
    description: 'A technical club focused on hands-on projects and innovation',
    logo: 'C:\Users\hp\Desktop\Krishnendu IIITK\sem3\DSA\mini_project\college_companion\assets\betalabs.png',
    mainLeads: [
      {'name': 'Alice Chen', 'email': 'alice@uni.com'},
    ],
    subClubs: [
      {
        'name': 'App Dev',
        'description': 'Mobile application development',
        'leads': [
          {'name': 'Raj Malhotra', 'email': 'raj@uni.com'}
        ]
      },
      {
        'name': 'IoT & Cloud',
        'description': 'Internet of Things and cloud computing',
        'leads': [
          {'name': 'Priya Iyer', 'email': 'priya@uni.com'}
        ]
      },
      {
        'name': 'AI-DS',
        'description': 'Artificial Intelligence and Data Science',
        'leads': [
          {'name': 'Arun Kumar', 'email': 'arun@uni.com'}
        ]
      },
      {
        'name': 'Web Dev',
        'description': 'Web development and design',
        'leads': [
          {'name': 'Siddharth Rao', 'email': 'siddharth@uni.com'}
        ]
      },
      {
        'name': 'Robotics',
        'description': 'Robotics and automation projects',
        'leads': [
          {'name': 'Ankit Verma', 'email': 'ankit@uni.com'}
        ]
      },
      {
        'name': 'Cyber Security',
        'description': 'Security and ethical hacking',
        'leads': [
          {'name': 'Rohan Desai', 'email': 'rohan@uni.com'}
        ]
      },
      {
        'name': 'Design',
        'description': 'UI/UX and graphic design',
        'leads': [
          {'name': 'Meera Nair', 'email': 'meera@uni.com'}
        ]
      },
      {
        'name': 'PR',
        'description': 'Public relations and outreach',
        'leads': [
          {'name': 'Varun Shah', 'email': 'varun@uni.com'}
        ]
      },
    ],
    contactEmail: 'betalabs@uni.com',
    instagramHandle: '@betalabs_uni',
  ),

  Club(
    id: 'c3',
    name: 'Trendles',
    category: 'Special Interest',
    description: 'Umbrella club for various special interest groups',
    logo: 'assets/trendles.png',
    mainLeads: [
      {'name': 'Neha Singh', 'email': 'neha@uni.com'},
    ],
    subClubs: [
      {
        'name': 'Litsoc',
        'description': 'Literary society for quizzing, debates, and anime culture',
        'leads': [
          {'name': 'Preeti Menon', 'email': 'preeti@uni.com'}
        ]
      },
      {
        'name': 'Finance Club',
        'description': 'Finance, trading, and economics discussions',
        'leads': [
          {'name': 'Vikram Joshi', 'email': 'vikram@uni.com'}
        ]
      },
      {
        'name': 'Chitrachaya',
        'description': 'Photography club for enthusiasts',
        'leads': [
          {'name': 'Karan Mehta', 'email': 'karan@uni.com'}
        ]
      },
      {
        'name': 'Social Impact',
        'description': 'Community service and social initiatives',
        'leads': [
          {'name': 'Anjali Nair', 'email': 'anjali@uni.com'}
        ]
      },
      {
        'name': 'Outreach PR',
        'description': 'Public relations and marketing',
        'leads': [
          {'name': 'Amit Kumar', 'email': 'amit@uni.com'}
        ]
      },
    ],
    contactEmail: 'trendles@uni.com',
    instagramHandle: '@trendles_uni',
  ),

  Club(
    id: 'c4',
    name: 'Sportec',
    category: 'Sports',
    description: 'Sports and athletic activities club',
    logo: 'assets/sportec.jpg',
    mainLeads: [
      {'name': 'Raj Malhotra', 'email': 'raj@uni.com'},
    ],
    subClubs: [],
    contactEmail: 'sportec@uni.com',
    instagramHandle: '@sportec_uni',
  ),

  Club(
    id: 'c5',
    name: 'Coders Club',
    category: 'Technical',
    description: 'Coding competitions, hackathons, and workshops',
    logo:'assets/cc.png',
    mainLeads: [
      {'name': 'Alice Chen', 'email': 'alice@uni.com'},
    ],
    subClubs: [],
    contactEmail: 'coders@uni.com',
    instagramHandle: '@codersclub_uni',
  ),

  Club(
    id: 'c6',
    name: 'GDSC',
    category: 'Technical',
    description: 'Google Developer Student Club - Learn Google technologies',
    logo: 'assets/gdsc.jpg',
    mainLeads: [
      {'name': 'Sneha Reddy', 'email': 'sneha@uni.com'},
    ],
    subClubs: [],
    contactEmail: 'gdsc@uni.com',
    instagramHandle: '@gdsc_uni',
  ),

  Club(
    id: 'c7',
    name: 'Enigma',
    category: 'Technical',
    description: 'AI/ML Club',
    logo: 'assets/enigma.jpg',
    mainLeads: [
      {'name': 'Ankit Verma', 'email': 'ankit@uni.com'},
    ],
    subClubs: [],
    contactEmail: 'enigma@uni.com',
    instagramHandle: '@enigma_uni',
  ),

  Club(
    id: 'c8',
    name: 'Mindquest',
    category: 'Academic',
    description: 'Mental Health focussed club',
    logo: 'assets/mindquest.jpg',
    mainLeads: [
      {'name': 'Rohan Desai', 'email': 'rohan@uni.com'},
    ],
    subClubs: [],
    contactEmail: 'mindquest@uni.com',
    instagramHandle: '@mindquest_uni',
  ),

  Club(
    id: 'c9',
    name: 'Cybersecurity',
    category: 'Technical',
    description: 'A club dedicated to ethical hacking, digital forensics, and building secure systems.',
    logo: 'assets/csy.png',
    mainLeads: [
      {'name': 'Ishita Roy', 'email': 'ishita@uni.com'},
    ],
    subClubs: [],
    contactEmail: 'cybersecurity@uni.com',
    instagramHandle: '@cybersec_uni',
  ),
];

