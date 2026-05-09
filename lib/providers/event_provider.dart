import 'package:flutter/material.dart';
import '../models/event.dart';
import '../models/ticket.dart';

class EventProvider extends ChangeNotifier {
  List<Event> _events = [];
  List<Ticket> _userTickets = [];

  List<Event> get events => _events;
  List<Event> get topPicks => _events.where((e) => e.category == 'Top Pick').toList();
  List<Event> get giveaways => _events.where((e) => e.category == 'Giveaway').toList();
  List<Event> get justAnnounced => _events.where((e) => e.category == 'Just Announced').toList();

  EventProvider() {
    _loadSampleEvents();
  }

  void _loadSampleEvents() {
    _events = [
      
      Event(
        id: 1,
        title: 'Teddy Afro - Ethiopika Concert',
        description: 'Experience the best of Ethiopian music with Teddy Afro live at Ethiopika. An unforgettable night of culture and rhythm.',
        date: DateTime(2026, 7, 23),
        startTime: '7:00 PM',
        endTime: '11:00 PM',
        location: 'Meskel Square, Addis Ababa',
        latitude: 9.0227,
        longitude: 38.7468,
        category: 'Top Pick',
        imageUrl: 'assets/images/pic7.png',
        maxTickets: 50000,
        price: 1500,
        currency: 'ETB',
        ticketsSold: 1200,
      ),
      Event(
        id: 2,
        title: 'BTS ARIRANG World Tour - Addis Ababa',
        description: 'BTS brings their FIRST energetic performance to Addis Ababa for one night only.',
        date: DateTime(2026, 6, 22),
        startTime: '8:00 PM',
        endTime: '11:30 PM',
        location: 'Adey Ababa Stadium, Addis Ababa',
        latitude: 9.0108,
        longitude: 38.7625,
        category: 'Top Pick',
        imageUrl: 'assets/images/pic8.png',
        maxTickets: 80000,
        price: 2500,
        currency: 'ETB',
        ticketsSold: 8900,
      ),
      Event(
        id: 3,
        title: 'Ethiopia Tamrit Expo 2025',
        description: 'The largest trade and investment expo in Ethiopia. Network with industry leaders.',
        date: DateTime(2026, 5, 7),
        startTime: '9:00 AM',
        endTime: '6:00 PM',
        location: 'Addis Convention Center, Addis Ababa',
        latitude: 9.0320,
        longitude: 38.7468,
        category: 'Giveaway',
        imageUrl: 'assets/images/pic9.png',
        maxTickets: 5000,
        price: 500,
        currency: 'ETB',
        ticketsSold: 2100,
      ),
      // Previous events 
      Event(
        id: 4,
        title: 'Great Ethiopian Run 2026',
        description: 'The largest run in Africa',
        date: DateTime(2026, 9, 10),
        startTime: '8:00 AM',
        endTime: '12:00 PM',
        location: 'Meskel Square, Addis Ababa',
        latitude: 9.0108,
        longitude: 38.7625,
        category: 'Top Pick',
        imageUrl: 'assets/images/pic5.png',
        maxTickets: 500,
        price: 300,
        currency: 'ETB',
        ticketsSold: 320,
      ),
      Event(
        id: 5,
        title: 'Ethio-Jazz Night',
        description: 'Live jazz with Mulatu Astatke at Ghion Hotel.',
        date: DateTime(2026, 6, 25),
        startTime: '7:00 PM',
        endTime: '10:00 PM',
        location: 'Ghion Hotel, Addis Ababa',
        latitude: 9.0171,
        longitude: 38.7601,
        category: 'Giveaway',
        imageUrl: 'assets/images/pic3.png',
        maxTickets: 200,
        price: 600,
        currency: 'ETB',
        ticketsSold: 145,
      ),
    ];
    notifyListeners();
  }

  void addEvent(Event event) {
    _events.add(event);
    notifyListeners();
  }

  void toggleFavorite(int eventId) {
    final index = _events.indexWhere((e) => e.id == eventId);
    if (index != -1) {
      _events[index].isFavorite = !_events[index].isFavorite;
      notifyListeners();
    }
  }

  void buyTicket(int eventId, String userId) {
    final index = _events.indexWhere((e) => e.id == eventId);
    if (index != -1 && _events[index].availableTickets > 0) {
      _events[index].ticketsSold++;
      _userTickets.add(Ticket(
        id: DateTime.now().millisecondsSinceEpoch,
        eventId: eventId,
        userId: userId,
        purchaseDate: DateTime.now(),
        qrCode: 'TICKET_${eventId}_${userId}_${DateTime.now().millisecondsSinceEpoch}',
      ));
      notifyListeners();
    }
  }

  List<Ticket> getTicketsForUser(String userId) {
    return _userTickets.where((t) => t.userId == userId).toList();
  }

  Event? getEventById(int id) {
    try {
      return _events.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }

  // Search events
  List<Event> searchEvents(String query) {
    if (query.isEmpty) return _events;
    final lowerQuery = query.toLowerCase();
    return _events.where((event) =>
      event.title.toLowerCase().contains(lowerQuery) ||
      event.location.toLowerCase().contains(lowerQuery)
    ).toList();
  }
}