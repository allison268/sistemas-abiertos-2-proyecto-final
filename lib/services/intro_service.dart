import 'package:shared_preferences/shared_preferences.dart';

/// Recuerda si el jugador ya vio la guía de cómo se juega, para mostrarla solo
/// la primera vez que entra desde este dispositivo.
class IntroService {
  static String _key(String username) => 'intro_vista_$username';

  static Future<bool> seen(String username) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key(username)) ?? false;
  }

  static Future<void> markSeen(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key(username), true);
  }
}
