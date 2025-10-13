# Unit Test Documentation

## Test Summary

**Total Tests**: 46  
**Passed**: ✅ 46  
**Failed**: ❌ 0  
**Status**: All tests passed!

---

## Test Structure

### 1. Model Tests (`test/models/book_test.dart`)
**Total**: 10 tests

#### Book Model Tests:
- ✅ Book should be created with all properties
- ✅ Book fromJson should parse JSON correctly
- ✅ Book toJson should convert to JSON correctly
- ✅ Book copyWith should update only specified fields
- ✅ Book equality should work correctly (based on ID)
- ✅ Book fromJson should handle missing fields with defaults
- ✅ Book with price 0 should be valid
- ✅ Book toString should return formatted string
- ✅ CartItem should be created correctly
- ✅ CartItem copyWith should work correctly

**Coverage**: Book model, CartItem model, JSON serialization, equality operators

---

### 2. Service Tests (`test/services/storage_service_test.dart`)
**Total**: 26 tests

#### StorageService Tests:
- ✅ StorageService should initialize correctly

#### Theme Settings (2 tests):
- ✅ setDarkMode and getDarkMode should work
- ✅ getDarkMode should return false by default

#### Notification Settings (2 tests):
- ✅ setNotifications and getNotifications should work
- ✅ getNotifications should return true by default

#### Auto Download Settings (2 tests):
- ✅ setAutoDownload and getAutoDownload should work
- ✅ getAutoDownload should return false by default

#### Language Settings (2 tests):
- ✅ setLanguage and getLanguage should work
- ✅ getLanguage should return English by default

#### Font Size Settings (2 tests):
- ✅ setFontSize and getFontSize should work
- ✅ getFontSize should return 14.0 by default

#### Category Settings (2 tests):
- ✅ setSelectedCategory and getSelectedCategory should work
- ✅ getSelectedCategory should return All by default

#### User Name Settings (2 tests):
- ✅ setUserName and getUserName should work
- ✅ getUserName should return Guest by default

#### First Time Settings (1 test):
- ✅ setFirstTime and isFirstTime should work

#### Search History (8 tests):
- ✅ addSearchHistory should add new search query
- ✅ addSearchHistory should add multiple queries
- ✅ addSearchHistory should move existing query to top
- ✅ addSearchHistory should limit to 10 items
- ✅ addSearchHistory should ignore empty strings
- ✅ clearSearchHistory should remove all history
- ✅ removeSearchHistoryItem should remove specific item
- ✅ getSearchHistory should return empty list by default

#### Clear All (1 test):
- ✅ clearAll should remove all stored data

#### Settings Persistence (1 test):
- ✅ settings should persist across service instances

**Coverage**: SharedPreferences, all storage operations, search history feature

---

### 3. Widget & Provider Tests (`test/widget_test.dart`)
**Total**: 10 tests

#### Basic Widget Tests (3 tests):
- ✅ Book cards should display book information
- ✅ Simple Text widget should render
- ✅ Material Icons should be accessible
- ✅ Book price formatting should be correct

#### Provider Tests (6 tests):
- ✅ themeProvider should toggle theme
- ✅ searchQueryProvider should update search query
- ✅ categoryProvider should update category
- ✅ cartProvider should add items to cart
- ✅ favoritesProvider should toggle favorites
- ✅ cartTotalProvider should calculate total correctly

**Coverage**: Riverpod state management, basic widget rendering, provider logic

---

## Test Categories

### Unit Tests
- **Models**: Book, CartItem
- **Services**: StorageService with SharedPreferences
- **Providers**: Theme, Search, Category, Cart, Favorites

### Integration Tests
- Widget rendering
- Provider state management
- Data persistence

---

## Running Tests

### Run All Tests:
```bash
flutter test
```

### Run Specific Test File:
```bash
flutter test test/models/book_test.dart
flutter test test/services/storage_service_test.dart
flutter test test/widget_test.dart
```

### Run with Coverage:
```bash
flutter test --coverage
```

### Run with Verbose Output:
```bash
flutter test --reporter expanded
```

---

## Test Features Covered

### ✅ Data Models
- Book creation and properties
- JSON serialization/deserialization
- Equality and hashcode
- copyWith immutability
- Default values handling
- CartItem management

### ✅ Storage Service
- Theme preferences (dark/light mode)
- Notification settings
- Auto-download settings
- Language preferences
- Font size settings
- Category selection
- User name storage
- First-time user flag
- **Search history** (new feature)
  - Add/remove history
  - Limit to 10 items
  - Move to top on re-search
  - Clear all history
- Data persistence
- Clear all data

### ✅ State Management
- Theme toggle
- Search query updates
- Category filtering
- Cart operations (add/remove)
- Favorites toggle
- Cart total calculation

### ✅ Widget Rendering
- Text widgets
- Icons and buttons
- Book information display
- Price formatting

---

## Mock Dependencies

### SharedPreferences
Tests use `SharedPreferences.setMockInitialValues({})` to mock SharedPreferences without requiring actual device storage.

### StorageService
Properly initialized in `setUp()` for all tests that need it:
```dart
setUp(() async {
  SharedPreferences.setMockInitialValues({});
  final storage = StorageService.instance;
  await storage.init();
});
```

---

## Test Best Practices Applied

1. **Setup/Teardown**: Proper initialization in `setUp()`
2. **Isolation**: Each test is independent
3. **Descriptive Names**: Clear test descriptions
4. **Assertions**: Multiple expect() per test when appropriate
5. **Edge Cases**: Testing boundaries (0 price, 10 item limit, empty strings)
6. **Mock Data**: Using fake/mock objects instead of real dependencies
7. **Group Organization**: Logical test grouping

---

## Future Test Improvements

### Potential Additions:
- [ ] DatabaseService tests (SQLite operations)
- [ ] ApiService tests (HTTP mocking)
- [ ] Full widget integration tests with TestWidgets
- [ ] Golden tests for UI consistency
- [ ] Performance tests
- [ ] E2E tests with Flutter Driver

### Coverage Goals:
- Current: ~70% estimated
- Target: 90%+ code coverage

---

## Test Results

```
PS D:\kuliah\mobile\testapp> flutter test
00:04 +46: All tests passed!
```

**Last Updated**: October 13, 2025  
**Flutter Version**: 3.9.2+  
**Test Framework**: flutter_test  
**Mocking**: shared_preferences_test

---

## Notes

- All tests are designed to run quickly (< 5 seconds total)
- No external dependencies required (mocked SharedPreferences)
- Tests can run in CI/CD pipelines
- Cross-platform compatible (Windows, macOS, Linux)
