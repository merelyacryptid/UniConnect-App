import '../models/user.dart';

List<User> mockUsers = [
  User(
    id: 'u1',
    name: 'Sarah',
    batch: '2025',
    interests: ['Coding', 'Music'],
    timetable: {'Monday': 'Math 9am', 'Tuesday': 'Physics 10am'},
    rsvpEvents: ['e1', 'e3', 'e6'],
    friends: ['u2', 'u3'],
    password:'pss1'
  ),
  User(
    id: 'u2',
    name: 'Arjun',
    batch: '2025',
    interests: ['Sports', 'Music'],
    timetable: {'Monday': 'PE 10am', 'Tuesday': 'Chemistry 11am'},
    rsvpEvents: ['e2', 'e4'],
    friends: ['u1', 'u4'],
    password:'pss2'
  ),
  User(
    id: 'u3',
    name: 'Maya',
    batch: '2024',
    interests: ['Dance', 'Art'],
    timetable: {'Monday': 'Dance 2pm', 'Wednesday': 'Art 11am'},
    rsvpEvents: ['e1', 'e5', 'e7'],
    friends: ['u1', 'u5'],
    password:'pss3'
  ),
  User(
    id: 'u4',
    name: 'Rohan',
    batch: '2025',
    interests: ['Coding', 'Gaming'],
    timetable: {'Tuesday': 'Coding 3pm', 'Thursday': 'Gaming 5pm'},
    rsvpEvents: ['e2', 'e6'],
    friends: ['u2'],
    password:'pss4'
  ),
  User(
    id: 'u5',
    name: 'Anika',
    batch: '2024',
    interests: ['Music', 'Photography'],
    timetable: {'Wednesday': 'Music 1pm', 'Friday': 'Photography 10am'},
    rsvpEvents: ['e3', 'e5', 'e7'],
    friends: ['u3'],
    password:'pss5'
  ),
];
