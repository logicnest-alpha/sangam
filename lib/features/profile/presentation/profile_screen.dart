import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sangam/features/auth/domain/auth_repository.dart';
import 'package:sangam/features/campaign/domain/campaign_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  bool _isEditing = false;
  bool _isSaving = false;
  String? _error;

  User? get _currentUser => Supabase.instance.client.auth.currentUser;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _loadProfile() {
    final metadata = _currentUser?.userMetadata;
    _nameController.text = metadata?['full_name'] as String? ?? '';
  }

  Future<void> _saveProfile() async {
    setState(() {
      _error = null;
      _isSaving = true;
    });

    try {
      final repository = ref.read(authRepositoryProvider);
      await repository.updateProfile(_nameController.text.trim());
      setState(() {
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
    } catch (error) {
      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final displayName = _nameController.text.isNotEmpty ? _nameController.text : 'Anonymous';
    final email = _currentUser?.email ?? 'No email available';
    final userId = _currentUser?.id ?? 'Unknown ID';
    final memberSince = _currentUser?.createdAt != null
        ? DateTime.parse(_currentUser!.createdAt).toLocal().toString().split(' ').first
        : 'Unknown';

    final campaignCount = ref.watch(campaignListProvider).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _isSaving
                  ? null
                  : () {
                      setState(() {
                        if (_isEditing) {
                          _loadProfile(); // Reset input
                        }
                        _isEditing = !_isEditing;
                      });
                    },
              child: Text(
                _isEditing ? 'Cancel' : 'Edit',
                style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          children: [
            // User identity header card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: colorScheme.outlineVariant.withAlpha(60)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(6),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withAlpha(20),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.person, size: 36, color: colorScheme.primary),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_isEditing)
                              TextField(
                                controller: _nameController,
                                decoration: const InputDecoration(
                                  labelText: 'Full name',
                                  contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                ),
                              )
                            else
                              Text(
                                displayName,
                                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
                              ),
                            const SizedBox(height: 4),
                            Text(email, style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest.withAlpha(50),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Member since $memberSince',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: colorScheme.onSurfaceVariant),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withAlpha(15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'ID: ${userId.substring(0, 8).toUpperCase()}',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            
            if (_isEditing) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save profile'),
                ),
              ),
            ],
            
            const SizedBox(height: 28),
            
            // Statistics Grid dashboard
            Text(
              'My Impact Statistics',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _MiniStatCard(
                  title: 'Campaigns',
                  value: '$campaignCount',
                  icon: Icons.eco_outlined,
                  color: Colors.green,
                ),
                _MiniStatCard(
                  title: 'Hours spent',
                  value: '${campaignCount * 2} hrs',
                  icon: Icons.timer_outlined,
                  color: Colors.blue,
                ),
                const SizedBox(width: 12),
                _MiniStatCard(
                  title: 'Volunteer Rating',
                  value: campaignCount > 0 ? '5.0 ★' : 'New',
                  icon: Icons.star_outline_outlined,
                  color: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 28),
            
            // Profile details details cards
            Text(
              'Personal info',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colorScheme.outlineVariant.withAlpha(60)),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.person_outline, color: colorScheme.primary),
                    title: const Text('Full name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text(displayName, style: const TextStyle(fontSize: 13)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.email_outlined, color: colorScheme.primary),
                    title: const Text('Email address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text(email, style: const TextStyle(fontSize: 13)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.calendar_today_outlined, color: colorScheme.primary),
                    title: const Text('Registered date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text(memberSince, style: const TextStyle(fontSize: 13)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            
            // Activity tracking card
            Text(
              'Activity summary',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colorScheme.outlineVariant.withAlpha(60)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    campaignCount > 0 ? 'Active campaign posts' : 'No campaign activity yet',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    campaignCount > 0
                        ? 'You have posted $campaignCount campaign${campaignCount == 1 ? '' : 's'}. Keep sharing local action to grow your impact!'
                        : 'Post a cleanup event or civic issue to start measuring volunteer hours and community impact.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            
            // Logout action button
            if (!_isEditing)
              SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: _isSaving
                      ? null
                      : () async {
                          setState(() {
                            _isSaving = true;
                          });
                          try {
                            await ref.read(authRepositoryProvider).signOut();
                          } finally {
                            if (mounted) {
                              setState(() {
                                _isSaving = false;
                              });
                            }
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: BorderSide(color: Colors.red.withAlpha(80), width: 1.5),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign out'),
                ),
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MiniStatCard({
    required this.title,
    required this.value,
    required this.icon,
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w900, fontSize: 16),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 10, color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
