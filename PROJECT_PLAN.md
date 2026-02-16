# Orizon Mobile - Project Configuration Plan

## Information Gathered
- **Current pubspec.yaml**: Basic Flutter project template with minimal dependencies
- **Target configuration**: Full-featured real estate mobile app (Orizon Immo)
- **Main.dart**: Default counter app template

## Plan

### 1. Update pubspec.yaml
**File**: `pubspec.yaml`

**Changes**:
- Update name to "orizon_mobile"
- Update description to "Application mobile Orizon Immo"
- Set SDK constraint to `>=3.0.0 <4.0.0`
- Add all dependencies:
  - State Management: provider
  - Network: http, dio
  - Local Storage: shared_preferences, flutter_secure_storage
  - UI Components: cupertino_icons, cached_network_image, image_picker, photo_view, flutter_svg, shimmer
  - Maps & Location: google_maps_flutter, geolocator, geocoding
  - Utilities: intl, url_launcher, path_provider, permission_handler, connectivity_plus, uuid, logger
  - Notifications: firebase_core, firebase_messaging, flutter_local_notifications
  - Forms & Validation: flutter_form_builder, form_builder_validators
  - Animation: lottie, flutter_animate
- Add dev_dependencies: flutter_test, flutter_lints, mockito, build_runner
- Configure assets paths: assets/images/, assets/images/icons/, assets/translations/
- Configure fonts: Poppins (Regular and Bold)

### 2. Create lib/app/theme.dart
**File**: `lib/app/theme.dart`

**Content**: Complete theme configuration with:
- Primary color (0xFF2196F3)
- Secondary color (0xFFFF9800)
- Accent color (0xFF4CAF50)
- Error color (0xFFF44336)
- Light theme with Material3, custom app bar, card theme, input decoration, elevated buttons
- Dark theme with Material3

## Dependent Files to be Edited
- `pubspec.yaml` - Main configuration file
- `lib/app/theme.dart` - New file for theme configuration

## Followup Steps
1. Run `flutter pub get` to install dependencies
2. Create required asset directories:
   - assets/images/
   - assets/images/icons/
   - assets/translations/
3. Add font files:
   - assets/fonts/Poppins-Regular.ttf
   - assets/fonts/Poppins-Bold.ttf
4. Update main.dart to use the AppTheme

## Status: Awaiting User Confirmation
