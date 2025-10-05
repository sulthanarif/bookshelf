import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService instance = StorageService._init();
  StorageService._init();
  
  SharedPreferences? _prefs;
  
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('StorageService not initialized. Call init() first.');
    }
    return _prefs!;
  }
  
  // Theme settings
  Future<void> setDarkMode(bool isDark) async {
    await prefs.setBool('darkMode', isDark);
  }
  
  bool getDarkMode() {
    return prefs.getBool('darkMode') ?? false;
  }
  
  // Notifications settings
  Future<void> setNotifications(bool enabled) async {
    await prefs.setBool('notifications', enabled);
  }
  
  bool getNotifications() {
    return prefs.getBool('notifications') ?? true;
  }
  
  // Auto download settings
  Future<void> setAutoDownload(bool enabled) async {
    await prefs.setBool('autoDownload', enabled);
  }
  
  bool getAutoDownload() {
    return prefs.getBool('autoDownload') ?? false;
  }
  
  // Language settings
  Future<void> setLanguage(String language) async {
    await prefs.setString('language', language);
  }
  
  String getLanguage() {
    return prefs.getString('language') ?? 'English';
  }
  
  // Font size settings
  Future<void> setFontSize(double size) async {
    await prefs.setDouble('fontSize', size);
  }
  
  double getFontSize() {
    return prefs.getDouble('fontSize') ?? 14.0;
  }
  
  // Selected category
  Future<void> setSelectedCategory(String category) async {
    await prefs.setString('selectedCategory', category);
  }
  
  String getSelectedCategory() {
    return prefs.getString('selectedCategory') ?? 'All';
  }
  
  // User name (for personalization)
  Future<void> setUserName(String name) async {
    await prefs.setString('userName', name);
  }
  
  String getUserName() {
    return prefs.getString('userName') ?? 'Guest';
  }
  
  // First time user
  Future<void> setFirstTime(bool isFirst) async {
    await prefs.setBool('firstTime', isFirst);
  }
  
  bool isFirstTime() {
    return prefs.getBool('firstTime') ?? true;
  }
  
  // Search history
  Future<void> addSearchHistory(String query) async {
    if (query.trim().isEmpty) return;
    
    List<String> history = getSearchHistory();
    
    // Remove if already exists (to move to top)
    history.remove(query);
    
    // Add to beginning
    history.insert(0, query);
    
    // Keep only last 10 searches
    if (history.length > 10) {
      history = history.sublist(0, 10);
    }
    
    await prefs.setStringList('searchHistory', history);
  }
  
  List<String> getSearchHistory() {
    return prefs.getStringList('searchHistory') ?? [];
  }
  
  Future<void> clearSearchHistory() async {
    await prefs.remove('searchHistory');
  }
  
  Future<void> removeSearchHistoryItem(String query) async {
    List<String> history = getSearchHistory();
    history.remove(query);
    await prefs.setStringList('searchHistory', history);
  }
  
  // Clear all data
  Future<void> clearAll() async {
    await prefs.clear();
  }
  
  // Save all settings at once
  Future<void> saveSettings({
    bool? darkMode,
    bool? notifications,
    bool? autoDownload,
    String? language,
    double? fontSize,
  }) async {
    if (darkMode != null) await setDarkMode(darkMode);
    if (notifications != null) await setNotifications(notifications);
    if (autoDownload != null) await setAutoDownload(autoDownload);
    if (language != null) await setLanguage(language);
    if (fontSize != null) await setFontSize(fontSize);
  }
  
  // Load all settings
  Map<String, dynamic> loadSettings() {
    return {
      'darkMode': getDarkMode(),
      'notifications': getNotifications(),
      'autoDownload': getAutoDownload(),
      'language': getLanguage(),
      'fontSize': getFontSize(),
      'userName': getUserName(),
    };
  }
}
