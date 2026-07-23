# TODO: Perbaiki Fitur Maps "Pilih Tujuan"

## Progress

- [x] Analyze codebase (read all relevant files)
- [x] Get plan approval from user
- [x] **Implement changes in `lib/screens/touring/create_touring_screen.dart`**
  - [x] Change `_pickDestination()` to use `MapPickerSheet.show()` instead of `LocationSearchDelegate`
  - [x] Add `_destAddress` variable to store full address from map picker
  - [x] Update destination `_buildMapPickerField` to show coordinates like meeting point
  - [x] Update `_createTouring()` to use `_destAddress` for destination field text
- [x] Remove unused imports (`geocoding_service`, `location_search_delegate`)
- [x] Verify the changes compile with `flutter analyze`
