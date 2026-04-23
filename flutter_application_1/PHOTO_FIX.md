# Photo Display Fix

## Problem
Meal photos were showing a broken image icon instead of the actual food photos.

## Root Causes

### 1. Incorrect URL Construction
The Flutter app was incorrectly constructing photo URLs by concatenating `ApiService.storageUrl` + `meal['photo_path']`, but the Laravel backend already returns a complete URL in the `photo_url` field.

### 2. Android Emulator Localhost Issue
The backend returns URLs with `http://127.0.0.1:8000` or `http://localhost:8000`, but Android emulator cannot reach `127.0.0.1` (that's the emulator's own localhost). It needs `http://10.0.2.2:8000` to reach the host machine.

## Solutions

### Solution 1: Use photo_url from API
**Before (Wrong):**
```dart
final photoUrl = '${ApiService.storageUrl}/${meal['photo_path']}';
// Result: http://127.0.0.1:8000/storage/meals/xyz.jpg (constructed)
```

**After (Correct):**
```dart
final photoUrl = meal['photo_url'] as String?;
// Result: http://127.0.0.1:8000/storage/meals/xyz.jpg (from API)
```

### Solution 2: Fix URLs for Android Emulator
Added `ApiService.fixPhotoUrl()` helper that automatically replaces `127.0.0.1` or `localhost` with `10.0.2.2` when running on Android:

```dart
static String fixPhotoUrl(String? url) {
  if (url == null || url.isEmpty) return '';
  
  // If running on Android emulator, replace 127.0.0.1 or localhost with 10.0.2.2
  if (!kIsWeb && Platform.isAndroid) {
    return url
        .replaceAll('http://127.0.0.1:8000', 'http://10.0.2.2:8000')
        .replaceAll('http://localhost:8000', 'http://10.0.2.2:8000');
  }
  
  return url;
}
```

## Backend Implementation
The `Meal` model has a `photo_url` accessor that automatically generates the complete URL:

```php
// backend/app/Models/Meal.php
protected $appends = ['photo_url'];

public function getPhotoUrlAttribute()
{
    if (!$this->photo_path) {
        return null;
    }
    return url('storage/' . $this->photo_path);
}
```

## Changes Made

### 1. api_service.dart
- ✅ Added `fixPhotoUrl()` helper method
- ✅ Automatically handles Android emulator localhost issue

### 2. home_screen.dart
- ✅ Changed from constructing URL with `photo_path` to using `photo_url` directly
- ✅ Uses `ApiService.fixPhotoUrl()` to handle Android emulator
- ✅ Added loading indicator while image loads
- ✅ Improved error handling

### 3. dashboard_screen.dart
- ✅ Changed from constructing URL with `photo_path` to using `photo_url` directly
- ✅ Uses `ApiService.fixPhotoUrl()` to handle Android emulator
- ✅ Added loading indicator while image loads
- ✅ Improved error handling

## Testing

### On Android Emulator:
1. Upload a meal with photo
2. Backend returns: `"photo_url": "http://127.0.0.1:8000/storage/meals/xyz.jpg"`
3. Flutter converts to: `"http://10.0.2.2:8000/storage/meals/xyz.jpg"`
4. Photo displays correctly ✅

### On iOS Simulator / Web / Desktop:
1. Upload a meal with photo
2. Backend returns: `"photo_url": "http://127.0.0.1:8000/storage/meals/xyz.jpg"`
3. Flutter uses URL as-is
4. Photo displays correctly ✅

## API Response Example
```json
{
  "id": 16,
  "name": "My Delicious Lunch",
  "photo_path": "meals/0P7a3dslI1jPgySONKj6hH4DWfwwikcrK6OfXy4z.jpg",
  "photo_url": "http://127.0.0.1:8000/storage/meals/0P7a3dslI1jPgySONKj6hH4DWfwwikcrK6OfXy4z.jpg",
  "total_calories": 530,
  "food_logs": [...]
}
```

## Platform-Specific Behavior

| Platform | Backend URL | Flutter Converts To | Works? |
|----------|-------------|---------------------|--------|
| Android Emulator | `http://127.0.0.1:8000/...` | `http://10.0.2.2:8000/...` | ✅ |
| Android Emulator | `http://localhost:8000/...` | `http://10.0.2.2:8000/...` | ✅ |
| iOS Simulator | `http://127.0.0.1:8000/...` | (no change) | ✅ |
| Web | `http://127.0.0.1:8000/...` | (no change) | ✅ |
| Desktop | `http://127.0.0.1:8000/...` | (no change) | ✅ |

## Notes
- ✅ Always use `photo_url` field from API response
- ✅ Always pass URLs through `ApiService.fixPhotoUrl()`
- ✅ Never construct URLs manually from `photo_path`
- ✅ The backend handles URL generation with proper base URL
- ✅ Works across all platforms automatically
- ✅ Loading indicators show while images load
- ✅ Graceful error handling with broken image icon
