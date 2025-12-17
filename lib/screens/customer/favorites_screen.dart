import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import '../../models/service.dart';
import '../../models/staff.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Favorites', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primaryColor,
          tabs: const [
            Tab(text: 'Services'),
            Tab(text: 'Stylists'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildServicesTab(),
          _buildStylistsTab(),
        ],
      ),
    );
  }

  Widget _buildServicesTab() {
    if (_favoriteServices.isEmpty) {
      return _buildEmptyState('services');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _favoriteServices.length,
      itemBuilder: (context, index) {
        final service = _favoriteServices[index];
        return _buildServiceCard(service);
      },
    );
  }

  Widget _buildStylistsTab() {
    if (_favoriteStylists.isEmpty) {
      return _buildEmptyState('stylists');
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: _favoriteStylists.length,
      itemBuilder: (context, index) {
        final stylist = _favoriteStylists[index];
        return _buildStylistCard(stylist);
      },
    );
  }

  Widget _buildEmptyState(String type) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            type == 'services' ? Icons.build : Icons.person_outline,
            size: 64,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No favorite ${type} yet',
            style: AppTheme.bodyText1.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the heart icon on ${type} you like',
            style: AppTheme.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              if (type == 'services') {
                Navigator.of(context).pushNamed('/services');
              } else {
                // Navigate to staff selection or browse stylists
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Browse stylists feature coming soon!')),
                );
              }
            },
            child: Text('Browse ${type}'),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(Service service) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to appointments overview
          Navigator.of(context).pushNamed('/appointments');
        },
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: service.imageUrl != null && service.imageUrl!.isNotEmpty
                      ? Image.network(
                          service.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => const Icon(
                            Icons.broken_image,
                            color: AppTheme.primaryColor,
                            size: 30,
                          ),
                        )
                      : const Icon(
                          Icons.content_cut,
                          color: AppTheme.primaryColor,
                          size: 30,
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: AppTheme.headline3.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      service.description,
                      style: AppTheme.bodyText2,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 16, color: AppTheme.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          '${service.duration} min',
                          style: AppTheme.caption,
                        ),
                        const SizedBox(width: 16),
                        Icon(Icons.payments, size: 16, color: AppTheme.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          '₱${service.price}',
                          style: AppTheme.caption,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  // TODO: Remove from favorites
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${service.name} removed from favorites')),
                  );
                },
                icon: const Icon(
                  Icons.favorite,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStylistCard(Staff stylist) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to stylist profile or booking
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('View ${stylist.name} profile')),
          );
        },
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.secondaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: const Icon(
                  Icons.person,
                  color: AppTheme.secondaryColor,
                  size: 40,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                stylist.name,
                style: AppTheme.bodyText1.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                stylist.specialty,
                style: AppTheme.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, size: 16, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text(
                    '${stylist.rating}',
                    style: AppTheme.caption,
                  ),
                ],
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  // TODO: Remove from favorites
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${stylist.name} removed from favorites')),
                  );
                },
                icon: const Icon(
                  Icons.favorite,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Mock favorite data
final _favoriteServices = [
  Service(
    id: '1',
    name: 'Haircut',
    description: 'Professional haircut with styling',
    duration: 45,
    price: 35.0,
    category: 'Hair',
  ),
  Service(
    id: '2',
    name: 'Hair Color',
    description: 'Full hair coloring service',
    duration: 120,
    price: 85.0,
    category: 'Hair',
  ),
];

final _favoriteStylists = [
  Staff(
    id: '1',
    name: 'Alex Johnson',
    specialty: 'Hair Stylist',
    rating: 4.8,
    reviewCount: 127,
    services: [],
  ),
  Staff(
    id: '2',
    name: 'Maria Garcia',
    specialty: 'Beard Specialist',
    rating: 4.9,
    reviewCount: 89,
    services: [],
  ),
];