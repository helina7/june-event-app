import 'package:event_management/models/event.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/event_provider.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/event_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _selectedCategory = 'Home';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = ['Home', 'Top Picks', 'Giveaways', 'Just Announced', 'All Cities'];

  List<Event> _getFilteredEvents(EventProvider eventProvider) {
    List<Event> events = [];
    switch (_selectedCategory) {
      case 'Top Picks':
        events = eventProvider.topPicks.toList();
        break;
      case 'Giveaways':
        events = eventProvider.giveaways.toList();
        break;
      case 'Just Announced':
        events = eventProvider.justAnnounced.toList();
        break;
      case 'All Cities':
        events = eventProvider.events.toList();
        break;
      default:
        events = eventProvider.events.toList();
    }
    if (_searchQuery.trim().isNotEmpty) {
      final lowerQuery = _searchQuery.trim().toLowerCase();
      events = events.where((event) =>
          event.title.toLowerCase().contains(lowerQuery) ||
          event.location.toLowerCase().contains(lowerQuery)).toList();
    }
    return events;
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = Provider.of<EventProvider>(context);
    final filteredEvents = _getFilteredEvents(eventProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', height: 30,
                errorBuilder: (_, __, ___) => const Icon(Icons.event, size: 30)),
            const SizedBox(width: 8),
            const Text('June Event App', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(onPressed: () => _showSearchDialog(), icon: const Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BannerCarousel(
              bannerImages: const [
                'assets/images/pic8.png',
                'assets/images/pic2.png',
                'assets/images/pic3.png',
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 45,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = category),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: Chip(
                        label: Text(category),
                        backgroundColor: _selectedCategory == category ? Colors.deepPurple[100] : Colors.grey[200],
                        labelStyle: TextStyle(
                          color: _selectedCategory == category ? Colors.deepPurple[900] : Colors.black87,
                          fontWeight: _selectedCategory == category ? FontWeight.bold : FontWeight.normal,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_selectedCategory == 'Top Picks' || _selectedCategory == 'Home')
              const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Today's top picks", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    Text('Updated May 9', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            if (_searchQuery.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Search results for: "$_searchQuery" (${filteredEvents.length} events)',
                  style: const TextStyle(color: Colors.deepPurple),
                ),
              ),
            if (filteredEvents.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No events found')),
              )
            else
              ...filteredEvents.map((event) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: EventCard(event: event, showCategory: _selectedCategory == 'Home'),
              )),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showSearchDialog() {
    String tempQuery = _searchQuery;
    _searchController.text = _searchQuery;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Search Events'),
        content: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter event name or location',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => tempQuery = value,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() => _searchQuery = tempQuery);
              Navigator.pop(ctx);
              if (tempQuery.isNotEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Showing results for: "$tempQuery"'), duration: const Duration(seconds: 2)),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            child: const Text('Search',  style: TextStyle(color: Color.fromARGB(255, 185, 184, 187)),),
          ),
        ],
      ),
    );
  }
}