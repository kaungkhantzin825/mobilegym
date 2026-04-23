# Analytics & Profile Features

## ✅ Implemented Features

### 📊 **Analytics Tab (Stats)**

**Overview:**
- Comprehensive 30-day analytics dashboard
- Real-time data from `/api/analytics/report` and `/api/profile`
- Pull-to-refresh functionality
- Beautiful gradient stat cards

**Metrics Displayed:**

1. **🔥 Calories In**
   - Total calories consumed in last 30 days
   - Orange gradient card
   - Shows: value + "kcal" unit

2. **⚡ Calories Burned**
   - Total calories burned through workouts
   - Purple gradient card
   - Shows: value + "kcal" unit

3. **📈 Net Calories**
   - Calories In - Calories Burned
   - Blue gradient card
   - Shows: value + "kcal" unit

4. **🏋️ Workouts**
   - Total workout sessions completed
   - Green gradient card
   - Shows: count + "sessions" unit

5. **🍽️ Meals Logged**
   - Total meals tracked
   - Pink gradient card
   - Shows: count + "meals" unit

6. **⚖️ Current Weight**
   - User's current weight from profile
   - Lime green gradient card
   - Shows: weight + "kg" unit

**Profile Info Section:**
- Current Weight
- Target Weight
- Height (cm)
- Age (years)
- Shows "Not set" if data is missing

---

### ⚙️ **Settings Tab (Profile)**

**Profile Header:**
- Large circular avatar with gradient background
- User's initial letter in avatar
- User name and email display
- Beautiful shadow effects

**Settings Options:**

1. **👤 Edit Profile**
   - Opens bottom sheet with editable fields
   - Fields: Current Weight, Target Weight, Height, Age
   - Updates via `PATCH /api/profile`
   - Success notification on save
   - Loading state during save

2. **🔔 Notifications** (Coming Soon)
   - Placeholder for notification preferences
   - Shows "Coming Soon" snackbar

3. **🔒 Privacy & Security** (Coming Soon)
   - Placeholder for privacy settings
   - Shows "Coming Soon" snackbar

4. **❓ Help & Support** (Coming Soon)
   - Placeholder for help center
   - Shows "Coming Soon" snackbar

5. **ℹ️ About**
   - Shows app version (1.0.0)
   - App description
   - Beautiful dialog with app icon

6. **🚪 Log Out**
   - Red button at bottom
   - Confirmation dialog before logout
   - Clears auth token and navigates to login

---

## 🎨 UI Design

### Color Scheme:
- **Calories In**: Orange (#FF6B35)
- **Calories Burned**: Purple (#7C3AED)
- **Net Calories**: Blue (#3B82F6)
- **Workouts**: Green (#10B981)
- **Meals**: Pink (#EC4899)
- **Weight**: Lime Green (#C5FF40)

### Components:
- **Stat Cards**: 2-column grid with gradient icons
- **Profile Info**: Single card with icon rows
- **Settings Cards**: List with colored icons and arrows
- **Bottom Sheet**: Rounded corners, dark background
- **Dialogs**: Rounded corners, custom styling

---

## 📡 API Endpoints Used

### Analytics:
```
GET /api/analytics/report
Response: {
  "total_calories_consumed_30d": 15000,
  "total_calories_burned_30d": 8000,
  "net_calories": 7000,
  "workouts_count_30d": 12,
  "meals_logged_count_30d": 45
}
```

### Profile:
```
GET /api/profile
Response: {
  "current_weight": 75.5,
  "target_weight": 70.0,
  "height": 175,
  "age": 28
}

PATCH /api/profile
Body: {
  "current_weight": 75.5,
  "target_weight": 70.0,
  "height": 175,
  "age": 28
}
```

---

## 🔄 State Management

**Analytics Tab:**
- `_analytics` - Analytics data from API
- `_profile` - Profile data from API
- `_loading` - Loading state
- Auto-fetches on init
- Pull-to-refresh support

**Settings Tab:**
- Uses `AuthProvider` for user data
- Edit Profile sheet has local state
- Form controllers for input fields
- Loading state during save

---

## ✨ Features

### Analytics Tab:
- ✅ Real-time data fetching
- ✅ Pull-to-refresh
- ✅ Beautiful gradient cards
- ✅ Responsive grid layout
- ✅ Profile info display
- ✅ Handles missing data gracefully

### Settings Tab:
- ✅ Profile avatar with initial
- ✅ Editable profile fields
- ✅ Settings cards with icons
- ✅ Logout confirmation
- ✅ About dialog
- ✅ Coming soon placeholders
- ✅ Success/error notifications

---

## 🎯 User Flow

### View Analytics:
1. Tap "Stats" in bottom nav
2. See 30-day overview
3. Pull down to refresh
4. View profile info at bottom

### Edit Profile:
1. Tap "Settings" in bottom nav
2. Tap "Edit Profile" card
3. Bottom sheet opens
4. Fill in weight, height, age
5. Tap "Save Changes"
6. Success notification shows
7. Sheet closes automatically

### Logout:
1. Tap "Settings" in bottom nav
2. Tap "Log Out" button
3. Confirmation dialog appears
4. Tap "Log Out" to confirm
5. Redirected to login screen

---

## 📱 Screenshots

### Analytics Tab:
- Header with analytics icon
- 2x3 grid of stat cards
- Profile info section at bottom
- Pull-to-refresh indicator

### Settings Tab:
- Profile header with avatar
- List of settings cards
- Red logout button at bottom
- Edit profile bottom sheet
- Confirmation dialogs

---

## 🚀 Future Enhancements

### Planned Features:
- [ ] Charts and graphs for trends
- [ ] Weekly/monthly view toggle
- [ ] Export data functionality
- [ ] Notification preferences
- [ ] Privacy settings
- [ ] Help center integration
- [ ] Profile photo upload
- [ ] Theme customization
- [ ] Language selection
- [ ] Data backup/restore

---

## 🐛 Error Handling

- Gracefully handles API errors
- Shows "Not set" for missing data
- Loading states during operations
- Success/error notifications
- Fallback values (0 for numbers)

---

## 📝 Notes

- All data is fetched from Laravel backend
- Profile updates are saved to database
- Analytics calculated server-side
- Responsive design for all screen sizes
- Smooth animations and transitions
- Consistent with app theme
