import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sangam/features/campaign/domain/campaign_provider.dart';
import 'package:sangam/features/campaign/presentation/campaign_detail_screen.dart';
import 'package:sangam/features/map/presentation/map_screen.dart';

class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    // Dynamic calculations
    final campaigns = ref.watch(campaignListProvider);
    final campaignCount = campaigns.length;
    final xp = campaignCount * 200;
    final level = (xp / 500).floor() + 1;
    const nextLevelXp = 500;
    final currentXpInLevel = xp % 500;
    final progress = currentXpInLevel / nextLevelXp;

    // Filter joined campaigns
    final joinedCampaigns = campaigns.where((c) => c.isJoined).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Hub'),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        children: [
          // Volunteer Level Progression Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colorScheme.primary, colorScheme.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withAlpha(50),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(40),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.stars, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          xp >= 400 ? 'Community Leader' : 'Novice Volunteer',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ],
                    ),
                    Text(
                      'LV. $level',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Contribution Progress',
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress == 0 && campaignCount == 0 ? 0.05 : progress,
                    minHeight: 8,
                    backgroundColor: Colors.white.withAlpha(60),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '$currentXpInLevel / $nextLevelXp XP to Level ${level + 1}',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Joined Campaigns section
          Text(
            'Joined campaigns',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          
          if (joinedCampaigns.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colorScheme.outlineVariant.withAlpha(60)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No campaigns joined yet',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Explore local projects or launch a new initiative on the map to start building local momentum.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MapScreen()));
                      },
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text('Explore campaigns'),
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              children: joinedCampaigns.map((campaign) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: colorScheme.outlineVariant.withAlpha(60)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          campaign.imageUrl,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: 48,
                            height: 48,
                            color: colorScheme.primary.withAlpha(20),
                            child: Icon(Icons.eco, color: colorScheme.primary),
                          ),
                        ),
                      ),
                      title: Text(
                        campaign.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(campaign.location),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => CampaignDetailScreen(campaign: campaign),
                        ));
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 32),

          // Community Channels list
          Text(
            'Community groups',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
          ),
          const SizedBox(height: 12),
          
          _GroupTile(
            title: 'Mumbai Green Volunteers',
            subtitle: '124 members • Active nearby',
            icon: Icons.forest_outlined,
            iconBg: Colors.green.withAlpha(20),
            iconColor: Colors.green,
          ),
          const SizedBox(height: 12),
          _GroupTile(
            title: 'Juhu Cleanup Committee',
            subtitle: '86 members • Meeting Saturdays',
            icon: Icons.water_drop_outlined,
            iconBg: Colors.blue.withAlpha(20),
            iconColor: Colors.blue,
          ),
          const SizedBox(height: 12),
          _GroupTile(
            title: 'Civic Awareness Forum',
            subtitle: '53 members • Active discussions',
            icon: Icons.campaign_outlined,
            iconBg: Colors.orange.withAlpha(20),
            iconColor: Colors.orange,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _GroupTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant.withAlpha(60)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 15),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle, style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
        ),
        trailing: Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Joined $title group chat!')),
          );
        },
      ),
    );
  }
}
