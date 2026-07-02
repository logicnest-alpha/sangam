import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sangam/features/campaign/domain/campaign_model.dart';

class CampaignListNotifier extends StateNotifier<List<Campaign>> {
  CampaignListNotifier() : super([]);

  void addCampaign(Campaign campaign) {
    state = [campaign, ...state];
  }

  void removeCampaign(Campaign campaign) {
    state = state.where((item) => item != campaign).toList();
  }

  void toggleJoinCampaign(Campaign campaign) {
    state = state.map((item) {
      if (item.title == campaign.title) {
        final newJoined = !item.isJoined;
        return Campaign(
          title: item.title,
          location: item.location,
          description: item.description,
          imageUrl: item.imageUrl,
          latitude: item.latitude,
          longitude: item.longitude,
          tasks: item.tasks,
          volunteerCount: newJoined ? item.volunteerCount + 1 : item.volunteerCount - 1,
          isJoined: newJoined,
        );
      }
      return item;
    }).toList();
  }
}

final campaignListProvider = StateNotifierProvider<CampaignListNotifier, List<Campaign>>(
  (ref) => CampaignListNotifier(),
);
