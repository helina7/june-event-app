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
    
    // Filter by selected category
    switch (_selectedCategory) {
      case 'Top Picks':
        events = eventProvider.topPicks.toList(); // toList() to avoid reference issues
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
      default: // Home
        events = eventProvider.events.toList();
    }
    
    //Filter by search query if any
    if (_searchQuery.trim().isNotEmpty) {
      final lowerQuery = _searchQuery.trim().toLowerCase();
      events = events.where((event) =>
        event.title.toLowerCase().contains(lowerQuery) ||
        event.location.toLowerCase().contains(lowerQuery)
      ).toList();
    }
    
    return events;
  }

  void _onCategoryTapped(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  void _showSearchDialog(BuildContext context) {
    String tempQuery = _searchQuery;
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
          ),
          onChanged: (value) {
            tempQuery = value;
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              _searchController.clear();
              Navigator.pop(ctx);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _searchQuery = tempQuery;
              });
              Navigator.pop(ctx);
              if (tempQuery.isNotEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Showing results for: "$tempQuery"'), duration: const Duration(seconds: 2)),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Showing all events'), duration: const Duration(seconds: 1)),
                );
              }
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = Provider.of<EventProvider>(context);
    final filteredEvents = _getFilteredEvents(eventProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'images/logo.png',
              height: 30,
              errorBuilder: (_, __, ___) => const Icon(Icons.event, size: 30),
            ),
            const SizedBox(width: 8),
            const Text('June Event App', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _showSearchDialog(context),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications coming soon!')),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BannerCarousel(
              bannerImages: const [
                'assets/images/pic8.png',
                'assets/images/pic3.png',
                'assets/images/pic.png',
              ],
            ),
            const SizedBox(height: 16),
            // Category buttons
            SizedBox(
              height: 45,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  return GestureDetector(
                    onTap: () => _onCategoryTapped(category), // Use function to ensure rebuild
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
            // Header for top picks 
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
            //Show search query info
            if (_searchQuery.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Search results for: "$_searchQuery" (${filteredEvents.length} events)',
                  style: const TextStyle(color: Colors.deepPurple),
                ),
              ),
            //Events list
            if (filteredEvents.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No events found')),
              )
            else
              ...filteredEvents.map((event) => EventCard(event: event, showCategory: _selectedCategory == 'Home')),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
