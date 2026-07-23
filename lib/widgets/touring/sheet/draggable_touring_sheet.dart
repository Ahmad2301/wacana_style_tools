import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/touring_room_provider.dart';
import '../../touring/tabs/tab_members_widget.dart';
import '../../touring/tabs/tab_chat_widget.dart';
import '../../touring/tabs/tab_gallery_widget.dart';
import '../../touring/tabs/tab_route_widget.dart';
import '../../touring/tabs/tab_info_widget.dart';

/// Draggable Bottom Sheet — seperti Life360
///
/// Default tinggi ~35%.
/// Bisa digeser hingga fullscreen.
/// Berisi TabBar dengan 5 tab.
class DraggableTouringSheet extends ConsumerStatefulWidget {
  final String touringId;
  final void Function(double lat, double lng)? onMemberTap;

  const DraggableTouringSheet({
    super.key,
    required this.touringId,
    this.onMemberTap,
  });

  @override
  ConsumerState<DraggableTouringSheet> createState() =>
      _DraggableTouringSheetState();
}

class _DraggableTouringSheetState extends ConsumerState<DraggableTouringSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const Color _white = Colors.white;
  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _textLight = Color(0xFF757575);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        ref
            .read(touringRoomStateProvider.notifier)
            .setTab(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // TabBar
          TabBar(
            controller: _tabController,
            indicatorColor: _primaryRed,
            labelColor: _primaryRed,
            unselectedLabelColor: _textLight,
            labelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(fontSize: 11),
            tabs: const [
              Tab(icon: Icon(Icons.people_rounded, size: 20), text: 'Anggota'),
              Tab(icon: Icon(Icons.chat_rounded, size: 20), text: 'Chat'),
              Tab(
                icon: Icon(Icons.photo_library_rounded, size: 20),
                text: 'Galeri',
              ),
              Tab(icon: Icon(Icons.route_rounded, size: 20), text: 'Rute'),
              Tab(icon: Icon(Icons.info_rounded, size: 20), text: 'Info'),
            ],
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                TabMembersWidget(
                  touringId: widget.touringId,
                  onMemberTap: widget.onMemberTap,
                ),
                TabChatWidget(touringId: widget.touringId),
                TabGalleryWidget(touringId: widget.touringId),
                TabRouteWidget(touringId: widget.touringId),
                TabInfoWidget(touringId: widget.touringId),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
