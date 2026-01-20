import 'package:shared_preferences/shared_preferences.dart';

class ProgressStore {
  static const _key = 'highestUnlockedLevel';

  Future<int> getHighestUnlocked() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_key) ?? 1;
  }

  Future<void> setHighestUnlocked(int level) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, level);
  }

  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
