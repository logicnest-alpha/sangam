import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sangam/features/campaign/domain/campaign_model.dart';
import 'package:sangam/features/campaign/domain/campaign_provider.dart';

class CreateCampaignScreen extends ConsumerStatefulWidget {
  final double? latitude;
  final double? longitude;

  const CreateCampaignScreen({super.key, this.latitude, this.longitude});

  @override
  ConsumerState<CreateCampaignScreen> createState() => _CreateCampaignScreenState();
}

class _CreateCampaignScreenState extends ConsumerState<CreateCampaignScreen> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _tasksController = TextEditingController();
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    _tasksController.dispose();
    super.dispose();
  }

  Future<void> _saveCampaign() async {
    setState(() {
      _error = null;
    });

    final title = _titleController.text.trim();
    final location = _locationController.text.trim();
    final description = _descriptionController.text.trim();
    final imageUrl = _imageUrlController.text.trim();
    
    // Parse tasks
    final tasksText = _tasksController.text.trim();
    final tasks = tasksText.isEmpty
        ? <String>[]
        : tasksText
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

    if (title.isEmpty || location.isEmpty || description.isEmpty) {
      setState(() {
        _error = 'Please complete all required fields.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
    });

    await Future.delayed(const Duration(milliseconds: 600));

    final campaign = Campaign(
      title: title,
      location: location,
      description: description,
      imageUrl: imageUrl.isEmpty
          ? 'https://images.unsplash.com/photo-1493213918125-6ecb7f1cf8d7?auto=format&fit=crop&w=900&q=60'
          : imageUrl,
      latitude: widget.latitude ?? 19.0760,
      longitude: widget.longitude ?? 72.8777,
      tasks: tasks,
      volunteerCount: 0,
      isJoined: false,
    );

    ref.read(campaignListProvider.notifier).addCampaign(campaign);

    if (mounted) {
      setState(() {
        _isSaving = false;
      });

      // Show gorgeous checkmark success dialog
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withAlpha(20),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check_circle_outline, color: colorScheme.primary, size: 40),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Campaign Published!',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '"${campaign.title}" is now live on the map. Nearby volunteers will be notified to join.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Great!'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (mounted) {
        Navigator.of(context).pop(campaign);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Campaign'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Launch a new initiative. Share the location, descriptive details, and goals to attract volunteers.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),
              
              // Form Card container
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: colorScheme.outlineVariant.withAlpha(60)),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Campaign title',
                        prefixIcon: Icon(Icons.title),
                        hintText: 'e.g. Beach cleanup event',
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location name',
                        prefixIcon: Icon(Icons.location_on_outlined),
                        hintText: 'e.g. Juhu Beach, Mumbai',
                      ),
                    ),
                    if (widget.latitude != null && widget.longitude != null) ...[
                      const SizedBox(height: 18),
                      TextField(
                        controller: TextEditingController(
                          text: '${widget.latitude!.toStringAsFixed(5)}, ${widget.longitude!.toStringAsFixed(5)}',
                        ),
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Coordinates (dropped pin)',
                          prefixIcon: Icon(Icons.pin_drop_outlined),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    TextField(
                      controller: _imageUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Image URL',
                        prefixIcon: Icon(Icons.image_outlined),
                        hintText: 'e.g. https://unsplash.com/... (optional)',
                      ),
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _tasksController,
                      decoration: const InputDecoration(
                        labelText: 'What to do (tasks list)',
                        prefixIcon: Icon(Icons.checklist_outlined),
                        hintText: 'e.g. Gather plastics, Rake sand (comma separated)',
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description details',
                        prefixIcon: Icon(Icons.notes_outlined),
                        hintText: 'Provide a detailed overview of the goals, time, and activities...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 5,
                    ),
                  ],
                ),
              ),
              
              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.red.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!, style: const TextStyle(color: Colors.red))),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 32),
              
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveCampaign,
                  child: _isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Text('Post campaign'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
