import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sangam/features/campaign/domain/campaign_model.dart';
import 'package:sangam/features/campaign/domain/campaign_provider.dart';
import 'package:sangam/features/campaign/presentation/campaign_detail_screen.dart';
import 'package:sangam/features/campaign/presentation/create_campaign_screen.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapHotspot {
  final String title;
  final String location;
  final String description;
  final LatLng coordinates;
  final IconData icon;
  final Color color;
  final String category;

  _MapHotspot({
    required this.title,
    required this.location,
    required this.description,
    required this.coordinates,
    required this.icon,
    required this.color,
    required this.category,
  });
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  int _selectedFilterIndex = 0;
  final List<String> _filters = ['All Spots', 'Garbage hotspots', 'Waterlogging', 'Active events', 'NGO offices'];
  
  LatLng? _selectedLocation;

  final List<_MapHotspot> _staticHotspots = [];

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _openCreateCampaign() async {
    await Navigator.of(context).push<Campaign>(
      MaterialPageRoute(builder: (_) => const CreateCampaignScreen()),
    );
  }

  void _showCampaignPreview(Campaign campaign) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      elevation: 0,
      barrierColor: Colors.black.withAlpha(30),
      builder: (context) {
        return Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          decoration: BoxDecoration(
            color: theme.cardTheme.color ?? theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(color: colorScheme.outlineVariant.withAlpha(80)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                child: Image.network(
                  campaign.imageUrl,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 140,
                    color: colorScheme.primaryContainer,
                    child: Icon(Icons.image_not_supported, size: 48, color: colorScheme.onPrimaryContainer),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      campaign.title,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 16, color: colorScheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          campaign.location,
                          style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      campaign.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Close'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => CampaignDetailScreen(campaign: campaign),
                              ));
                            },
                            child: const Text('View details'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showHotspotPreview(_MapHotspot hotspot) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isNGO = hotspot.category == 'NGO offices';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      elevation: 0,
      barrierColor: Colors.black.withAlpha(30),
      builder: (context) {
        return Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          decoration: BoxDecoration(
            color: theme.cardTheme.color ?? theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(color: colorScheme.outlineVariant.withAlpha(80)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: hotspot.color.withAlpha(20),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(hotspot.icon, color: hotspot.color, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: hotspot.color.withAlpha(15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              hotspot.category.toUpperCase(),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: hotspot.color,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            hotspot.title,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 16, color: colorScheme.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text(
                      hotspot.location,
                      style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  hotspot.description,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Close'),
                      ),
                    ),
                    if (!isNGO) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => CreateCampaignScreen(
                                latitude: hotspot.coordinates.latitude,
                                longitude: hotspot.coordinates.longitude,
                              ),
                            ));
                          },
                          icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                          label: const Text('Post campaign'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final campaigns = ref.watch(campaignListProvider);

    // Apply filtering for static hotspots
    final List<_MapHotspot> visibleHotspots = [];
    if (_selectedFilterIndex == 0) {
      visibleHotspots.addAll(_staticHotspots);
    } else if (_selectedFilterIndex == 1) {
      visibleHotspots.addAll(_staticHotspots.where((h) => h.category == 'Garbage hotspots'));
    } else if (_selectedFilterIndex == 2) {
      visibleHotspots.addAll(_staticHotspots.where((h) => h.category == 'Waterlogging'));
    } else if (_selectedFilterIndex == 4) {
      visibleHotspots.addAll(_staticHotspots.where((h) => h.category == 'NGO offices'));
    }

    // Determine whether to display campaigns
    final bool showCampaigns = _selectedFilterIndex == 0 || _selectedFilterIndex == 3;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Map'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton.icon(
              onPressed: _openCreateCampaign,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Post campaign'),
              style: TextButton.styleFrom(
                backgroundColor: colorScheme.primary.withAlpha(20),
                foregroundColor: colorScheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Chips Section
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _filters.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedFilterIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedFilterIndex = index;
                        });
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? colorScheme.secondaryContainer : theme.cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : colorScheme.outlineVariant.withAlpha(80),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _filters[index],
                            style: TextStyle(
                              color: isSelected ? colorScheme.onSecondaryContainer : colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Map Widget View
          Expanded(
            child: Stack(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: colorScheme.outlineVariant.withAlpha(80)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        center: LatLng(19.0760, 72.8777),
                        zoom: 12,
                        minZoom: 3,
                        onTap: (tapPosition, point) {
                          setState(() {
                            _selectedLocation = point;
                          });
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.sangam',
                        ),
                        MarkerLayer(
                          markers: [
                            // Selection pin
                            if (_selectedLocation != null)
                              Marker(
                                point: _selectedLocation!,
                                width: 50,
                                height: 50,
                                builder: (context) => const Icon(
                                  Icons.location_on,
                                  size: 46,
                                  color: Colors.redAccent,
                                ),
                              ),
                            
                            // 1. Static Hotspots
                            ...visibleHotspots.map((hotspot) {
                              return Marker(
                                point: hotspot.coordinates,
                                width: 40,
                                height: 40,
                                builder: (context) => GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedLocation = null;
                                    });
                                    _showHotspotPreview(hotspot);
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: hotspot.color.withAlpha(30),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(hotspot.icon, color: hotspot.color, size: 24),
                                  ),
                                ),
                              );
                            }).toList(),

                            // 2. Active Campaign markers
                            if (showCampaigns)
                              ...campaigns.map((campaign) {
                                return Marker(
                                  point: LatLng(campaign.latitude, campaign.longitude),
                                  width: 44,
                                  height: 44,
                                  builder: (context) => _MapMarker(
                                    campaign: campaign,
                                    onTap: () {
                                      setState(() {
                                        _selectedLocation = null; // Clear selection pin
                                      });
                                      _showCampaignPreview(campaign);
                                    },
                                  ),
                                );
                              }).toList(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Overlay text instruction
                Positioned(
                  top: 16,
                  left: 36,
                  right: 36,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(160),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.info_outline, color: Colors.white, size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Tap map to drop a pin, or tap markers to preview campaigns.',
                              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Floating Action Button to post campaign at dropped pin!
                if (_selectedLocation != null)
                  Positioned(
                    bottom: 24,
                    left: 48,
                    right: 48,
                    child: FloatingActionButton.extended(
                      onPressed: () async {
                        final localLoc = _selectedLocation!;
                        setState(() {
                          _selectedLocation = null; // Reset selection pin
                        });
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CreateCampaignScreen(
                              latitude: localLoc.latitude,
                              longitude: localLoc.longitude,
                            ),
                          ),
                        );
                      },
                      backgroundColor: colorScheme.primary,
                      foregroundColor: Colors.white,
                      icon: const Icon(Icons.add_location_alt_outlined),
                      label: const Text('Post Campaign at selected spot', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _MapMarker extends StatefulWidget {
  final Campaign campaign;
  final VoidCallback onTap;

  const _MapMarker({required this.campaign, required this.onTap});

  @override
  State<_MapMarker> createState() => _MapMarkerState();
}

class _MapMarkerState extends State<_MapMarker> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ScaleTransition(
      scale: _animation,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.primary.withAlpha(60),
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(40),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.eco,
                size: 14,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
