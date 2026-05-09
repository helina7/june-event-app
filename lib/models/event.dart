import 'package:flutter/material.dart';

class Event {
  final int id;
  final String title;
  final String description;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String location;
  final double latitude;
  final double longitude;
  final String category;
  final String imageUrl;
  final int maxTickets;
  final double price;
  final String currency;
  int ticketsSold;
  bool isFavorite;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.category,
    required this.imageUrl,
    required this.maxTickets,
    required this.price,
    this.currency = 'ETB',
    this.ticketsSold = 0,
    this.isFavorite = false,
  });

  int get availableTickets => maxTickets - ticketsSold;
}