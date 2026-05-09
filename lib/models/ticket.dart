class Ticket {
  final int id;
  final int eventId;
  final String userId;
  final DateTime purchaseDate;
  final String qrCode; // mock

  Ticket({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.purchaseDate,
    required this.qrCode,
  });
}