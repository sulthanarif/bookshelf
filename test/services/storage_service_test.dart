import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testapp/services/storage_service.dart';

void main() {
  group('StorageService Tests', () {
    late StorageService storage;

    setUp(() async {
      // Set up fake shared preferences
      SharedPreferences.setMockInitialValues({});
      storage = StorageService.instance;
      await storage.init();
    });

    test('StorageService should initialize correctly', () {
      expect(storage.prefs, isNotNull);
    });

    group('Theme Settings', () {
      test('setDarkMode and getDarkMode should work', () async {
        await storage.setDarkMode(true);
        expect(storage.getDarkMode(), true);

        await storage.setDarkMode(false);
        expect(storage.getDarkMode(), false);
      });

      test('getDarkMode should return false by default', () {
        expect(storage.getDarkMode(), false);
      });
    });

    group('Notification Settings', () {
      test('setNotifications and getNotifications should work', () async {
        await storage.setNotifications(false);
        expect(storage.getNotifications(), false);

        await storage.setNotifications(true);
        expect(storage.getNotifications(), true);
      });

      test('getNotifications should return true by default', () {
        expect(storage.getNotifications(), true);
      });
    });

    group('Auto Download Settings', () {
      test('setAutoDownload and getAutoDownload should work', () async {
        await storage.setAutoDownload(true);
        expect(storage.getAutoDownload(), true);

        await storage.setAutoDownload(false);
        expect(storage.getAutoDownload(), false);
      });

      test('getAutoDownload should return false by default', () {
        expect(storage.getAutoDownload(), false);
      });
    });

    group('Language Settings', () {
      test('setLanguage and getLanguage should work', () async {
        await storage.setLanguage('Spanish');
        expect(storage.getLanguage(), 'Spanish');

        await storage.setLanguage('French');
        expect(storage.getLanguage(), 'French');
      });

      test('getLanguage should return English by default', () {
        expect(storage.getLanguage(), 'English');
      });
    });

    group('Font Size Settings', () {
      test('setFontSize and getFontSize should work', () async {
        await storage.setFontSize(18.0);
        expect(storage.getFontSize(), 18.0);

        await storage.setFontSize(12.0);
        expect(storage.getFontSize(), 12.0);
      });

      test('getFontSize should return 14.0 by default', () {
        expect(storage.getFontSize(), 14.0);
      });
    });

    group('Category Settings', () {
      test('setSelectedCategory and getSelectedCategory should work', () async {
        await storage.setSelectedCategory('Fiction');
        expect(storage.getSelectedCategory(), 'Fiction');

        await storage.setSelectedCategory('Science');
        expect(storage.getSelectedCategory(), 'Science');
      });

      test('getSelectedCategory should return All by default', () {
        expect(storage.getSelectedCategory(), 'All');
      });
    });

    group('User Name Settings', () {
      test('setUserName and getUserName should work', () async {
        await storage.setUserName('John Doe');
        expect(storage.getUserName(), 'John Doe');

        await storage.setUserName('Jane Smith');
        expect(storage.getUserName(), 'Jane Smith');
      });

      test('getUserName should return Guest by default', () {
        expect(storage.getUserName(), 'Guest');
      });
    });

    group('First Time Settings', () {
      test('setFirstTime and isFirstTime should work', () async {
        expect(storage.isFirstTime(), true); // Default is true

        await storage.setFirstTime(false);
        expect(storage.isFirstTime(), false);

        await storage.setFirstTime(true);
        expect(storage.isFirstTime(), true);
      });
    });

    group('Search History', () {
      test('addSearchHistory should add new search query', () async {
        await storage.addSearchHistory('Harry Potter');
        final history = storage.getSearchHistory();

        expect(history.length, 1);
        expect(history[0], 'Harry Potter');
      });

      test('addSearchHistory should add multiple queries', () async {
        await storage.addSearchHistory('Query 1');
        await storage.addSearchHistory('Query 2');
        await storage.addSearchHistory('Query 3');

        final history = storage.getSearchHistory();

        expect(history.length, 3);
        expect(history[0], 'Query 3'); // Latest first
        expect(history[1], 'Query 2');
        expect(history[2], 'Query 1');
      });

      test('addSearchHistory should move existing query to top', () async {
        await storage.addSearchHistory('Query 1');
        await storage.addSearchHistory('Query 2');
        await storage.addSearchHistory('Query 3');
        await storage.addSearchHistory('Query 1'); // Add again

        final history = storage.getSearchHistory();

        expect(history.length, 3); // Still 3, not 4
        expect(history[0], 'Query 1'); // Moved to top
        expect(history[1], 'Query 3');
        expect(history[2], 'Query 2');
      });

      test('addSearchHistory should limit to 10 items', () async {
        // Add 15 queries
        for (int i = 1; i <= 15; i++) {
          await storage.addSearchHistory('Query $i');
        }

        final history = storage.getSearchHistory();

        expect(history.length, 10); // Max 10
        expect(history[0], 'Query 15'); // Latest
        expect(history[9], 'Query 6'); // Oldest kept
      });

      test('addSearchHistory should ignore empty strings', () async {
        await storage.addSearchHistory('');
        await storage.addSearchHistory('  ');
        
        final history = storage.getSearchHistory();
        expect(history.length, 0);
      });

      test('clearSearchHistory should remove all history', () async {
        await storage.addSearchHistory('Query 1');
        await storage.addSearchHistory('Query 2');
        
        expect(storage.getSearchHistory().length, 2);

        await storage.clearSearchHistory();
        expect(storage.getSearchHistory().length, 0);
      });

      test('removeSearchHistoryItem should remove specific item', () async {
        await storage.addSearchHistory('Query 1');
        await storage.addSearchHistory('Query 2');
        await storage.addSearchHistory('Query 3');

        await storage.removeSearchHistoryItem('Query 2');

        final history = storage.getSearchHistory();
        expect(history.length, 2);
        expect(history.contains('Query 2'), false);
        expect(history.contains('Query 1'), true);
        expect(history.contains('Query 3'), true);
      });

      test('getSearchHistory should return empty list by default', () {
        expect(storage.getSearchHistory(), isEmpty);
      });
    });

    group('Clear All', () {
      test('clearAll should remove all stored data', () async {
        await storage.setDarkMode(true);
        await storage.setLanguage('Spanish');
        await storage.setFontSize(20.0);
        await storage.addSearchHistory('Test');

        await storage.clearAll();

        // All should be back to defaults
        expect(storage.getDarkMode(), false);
        expect(storage.getLanguage(), 'English');
        expect(storage.getFontSize(), 14.0);
        expect(storage.getSearchHistory(), isEmpty);
      });
    });

    group('Settings Persistence', () {
      test('settings should persist across service instances', () async {
        await storage.setDarkMode(true);
        await storage.setLanguage('German');
        await storage.addSearchHistory('Persistent Query');

        // Create new instance (simulate app restart)
        final newStorage = StorageService.instance;
        await newStorage.init();

        expect(newStorage.getDarkMode(), true);
        expect(newStorage.getLanguage(), 'German');
        expect(newStorage.getSearchHistory()[0], 'Persistent Query');
      });
    });
  });
}
