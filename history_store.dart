import 'package:shared_preferences/shared_preferences.dart';

class HistoryStore {
  static const _key = 'calculator_history';

  Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  Future<void> add(String record) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_key) ?? [];
    history.insert(0, record);

    if (history.length > 100) {
      history.removeRange(100, history.length);
    }

    await prefs.setStringList(_key, history);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}