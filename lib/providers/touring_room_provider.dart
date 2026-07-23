import 'package:flutter_riverpod/flutter_riverpod.dart';

/// State untuk Touring Room
class TouringRoomState {
  final int currentTabIndex;
  final double sheetFraction;
  final String mapLayerUrl;
  final int mapLayerIndex;
  final String? selectedMemberUid;
  final bool showInfoOverlay;
  final bool showInviteMenu;
  final bool isSOSActive;

  const TouringRoomState({
    this.currentTabIndex = 0,
    this.sheetFraction = 0.35,
    this.mapLayerUrl = '',
    this.mapLayerIndex = 0,
    this.selectedMemberUid,
    this.showInfoOverlay = true,
    this.showInviteMenu = false,
    this.isSOSActive = false,
  });

  TouringRoomState copyWith({
    int? currentTabIndex,
    double? sheetFraction,
    String? mapLayerUrl,
    int? mapLayerIndex,
    String? selectedMemberUid,
    bool? showInfoOverlay,
    bool? showInviteMenu,
    bool? isSOSActive,
  }) {
    return TouringRoomState(
      currentTabIndex: currentTabIndex ?? this.currentTabIndex,
      sheetFraction: sheetFraction ?? this.sheetFraction,
      mapLayerUrl: mapLayerUrl ?? this.mapLayerUrl,
      mapLayerIndex: mapLayerIndex ?? this.mapLayerIndex,
      selectedMemberUid: selectedMemberUid ?? this.selectedMemberUid,
      showInfoOverlay: showInfoOverlay ?? this.showInfoOverlay,
      showInviteMenu: showInviteMenu ?? this.showInviteMenu,
      isSOSActive: isSOSActive ?? this.isSOSActive,
    );
  }
}

/// Notifier untuk state Touring Room
class TouringRoomNotifier extends Notifier<TouringRoomState> {
  @override
  TouringRoomState build() {
    return const TouringRoomState();
  }

  void setTab(int index) {
    state = state.copyWith(currentTabIndex: index);
  }

  void setSheetFraction(double fraction) {
    state = state.copyWith(sheetFraction: fraction);
  }

  void setMapLayer(String url, int index) {
    state = state.copyWith(mapLayerUrl: url, mapLayerIndex: index);
  }

  void selectMember(String? uid) {
    state = state.copyWith(selectedMemberUid: uid);
  }

  void toggleInfoOverlay() {
    state = state.copyWith(showInfoOverlay: !state.showInfoOverlay);
  }

  void toggleInviteMenu() {
    state = state.copyWith(showInviteMenu: !state.showInviteMenu);
  }

  void setSOSActive(bool active) {
    state = state.copyWith(isSOSActive: active);
  }

  void reset() {
    state = const TouringRoomState();
  }
}

/// Provider untuk state Touring Room
final touringRoomStateProvider =
    NotifierProvider<TouringRoomNotifier, TouringRoomState>(
      TouringRoomNotifier.new,
    );
