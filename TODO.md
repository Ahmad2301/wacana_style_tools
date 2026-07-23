# Fix Plan - Wacana Style Tools - Progress Update

## Phase 1: Core Fixes (Compilation Blockers) ✅
- [x] Fix `withValues()` → `withOpacity()` in `dashboard_screen.dart` - **Done**
- [x] Fix `Touring()` constructor in `home_screen.dart` (add `description` field) - **Done**
- [x] Add `description` field to `Touring` model - **Done**
- [x] Delete orphaned files: `lib/SplashScreen.dart`, `lib/login.dart`, `lib/daftar.dart` - **Done**
- [x] Run `flutter analyze` to verify - **Done (102 issues remaining, mostly deprecation infos + 12 warnings)**

## Phase 2: Provider & Service Completeness (In Progress)
- [ ] Fix unused field `_isLiveActive` in `touring_room_screen.dart`
- [ ] Fix unused declaration `_showConvoyOverview` in `touring_room_screen.dart`
- [ ] Fix unused fields `_locationService`, `_lastUpdateTime` in `tracking_service.dart`
- [ ] Fix unused element `_updateEta` in `navigation_service.dart`
- [ ] Fix `prefer_is_empty` in `navigation_service.dart`
- [ ] Fix unused field `_cardBg` in `map_picker_sheet.dart`
- [ ] Fix unused fields `_white`, `_primaryRed` in `tab_gallery_widget.dart`
- [ ] Fix unused field `_white` in `tab_route_widget.dart`
- [ ] Fix dead code in `tab_route_widget.dart`

## Phase 3: Null Safety & Edge Cases
- [ ] Fix null safety in `create_touring_screen.dart` (serverTimestamp)
- [ ] Fix null safety in `navigation_service.dart`
- [ ] Fix `settings_screen.dart` mounted checks
- [ ] Fix `navigation_screen.dart` prefer_final_fields
- [ ] Fix `route_planner_sheet.dart` prefer_final_fields

## Phase 4: Clean Code & Optimization
- [ ] Fix `unnecessary_non_null_assertion` in `convoy_overview_sheet.dart`
- [ ] Fix `sized_box_for_whitespace` in `tab_chat_widget.dart`, `touring_chat_screen.dart`
- [ ] Fix `unnecessary_string_interpolations` in `member_marker.dart`
- [ ] Fix `prefer_interpolation_to_compose_strings` in `checkpoint_sheet.dart`
- [ ] Fix unused imports: `tab_gallery_widget.dart`, `tab_members_widget.dart`
- [ ] Fix `curly_braces_in_flow_control_structures` in `profile_screen.dart`
- [ ] Fix `use_build_context_synchronously` in `profile_screen.dart`
- [ ] Fix `deprecated_member_use` (withOpacity) across all files
- [ ] Fix `deprecated_member_use` (activeColor) in `settings_screen.dart`
- [ ] Fix `deprecated_member_use` (onPopPage) in `route_guard.dart`
- [ ] Fix `deprecated_member_use` (desiredAccuracy) in `map_picker_sheet.dart`

## Phase 5: Verification
- [ ] Run `flutter analyze` - final check
- [ ] Run `flutter build` - verify build
