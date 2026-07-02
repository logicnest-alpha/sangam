import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sangam/features/campaign/domain/campaign_model.dart';
import 'package:sangam/features/campaign/domain/campaign_provider.dart';
import 'package:sangam/features/chat/presentation/chat_screen.dart';

class CampaignDetailScreen extends ConsumerStatefulWidget {
  final Campaign campaign;

  const CampaignDetailScreen({super.key, required this.campaign});

  @override
  ConsumerState<CampaignDetailScreen> createState() => _CampaignDetailScreenState();
}

class _CampaignDetailScreenState extends ConsumerState<CampaignDetailScreen> {
  final Set<int> _completedTasks = {};

  void _toggleJoin(Campaign campaign) {
    ref.read(campaignListProvider.notifier).toggleJoinCampaign(campaign);
    
    // Check next state
    final nextJoinedState = !campaign.isJoined;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nextJoinedState
              ? 'Successfully joined "${campaign.title}"!'
              : 'Left "${campaign.title}" campaign.',
        ),
        backgroundColor: nextJoinedState ? Colors.green : Colors.grey[800],
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    // Retrieve live campaign from Riverpod state list to stay reactive
    final campaigns = ref.watch(campaignListProvider);
    final campaign = campaigns.firstWhere(
      (item) => item.title == widget.campaign.title,
      orElse: () => widget.campaign,
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Collapsing Sliver App Bar with Parallax Hero Image
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            stretch: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                campaign.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black45,
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'campaign_image_${campaign.title}',
                    child: Image.network(
                      campaign.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/images/planting.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  // Dark gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black54, Colors.transparent, Colors.black.withAlpha(204)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Details List Content
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Location Card block
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.location_on, color: colorScheme.primary, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Location',
                                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                              ),
                              Text(
                                campaign.location,
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Stat dashboard cards (Live volunteer counts!)
                    Row(
                      children: [
                        _StatBadge(
                          icon: Icons.groups_outlined,
                          value: '${campaign.volunteerCount} Joined',
                          label: 'Volunteers',
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 12),
                        const _StatBadge(
                          icon: Icons.outlined_flag,
                          value: '50 Target',
                          label: 'Goal needed',
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 12),
                        const _StatBadge(
                          icon: Icons.offline_bolt_outlined,
                          value: '+200 XP',
                          label: 'Impact reward',
                          color: Colors.purple,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Overview
                    Text(
                      'Campaign Overview',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      campaign.description,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.6, color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 36),

                    // Checklist ("What to do") Section
                    if (campaign.tasks.isNotEmpty) ...[
                      Text(
                        'What to do',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: colorScheme.outlineVariant.withAlpha(60)),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: campaign.tasks.length,
                          separatorBuilder: (_, __) => Divider(height: 1, color: colorScheme.outlineVariant.withAlpha(40)),
                          itemBuilder: (context, index) {
                            final task = campaign.tasks[index];
                            final isDone = _completedTasks.contains(index);
                            return CheckboxListTile(
                              value: isDone,
                              onChanged: (val) {
                                setState(() {
                                  if (val == true) {
                                    _completedTasks.add(index);
                                  } else {
                                    _completedTasks.remove(index);
                                  }
                                });
                              },
                              activeColor: colorScheme.primary,
                              title: Text(
                                task,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  decoration: isDone ? TextDecoration.lineThrough : null,
                                  color: isDone ? colorScheme.onSurfaceVariant.withAlpha(120) : colorScheme.onSurface,
                                ),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 36),
                    ],

                    // Inline Chat card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withAlpha(8),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: colorScheme.outlineVariant.withAlpha(60)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.forum_outlined, size: 36, color: colorScheme.primary),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Campaign Discussion',
                                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Coordinate actions and ask questions.',
                                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => ChatScreen(groupName: campaign.title),
                              ));
                            },
                            icon: Icon(Icons.arrow_forward, color: colorScheme.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Lower Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => ChatScreen(groupName: campaign.title),
                                ));
                              },
                              icon: const Icon(Icons.chat_bubble_outline),
                              label: const Text('Open chat'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: SizedBox(
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: () => _toggleJoin(campaign),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: campaign.isJoined ? Colors.grey[850] : colorScheme.primary,
                                foregroundColor: Colors.white,
                              ),
                              icon: Icon(campaign.isJoined ? Icons.check : Icons.add),
                              label: Text(campaign.isJoined ? 'Joined' : 'Join campaign'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatBadge({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colorScheme.outlineVariant.withAlpha(60)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 13),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 10, color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
