import 'package:shared_preferences/shared_preferences.dart';

class UserPrefs {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static bool get hasCompletedOnboarding => _prefs.getBool('hasCompletedOnboarding') ?? false;
  static Future<void> setHasCompletedOnboarding(bool v) => _prefs.setBool('hasCompletedOnboarding', v);

  static String get userName => _prefs.getString('userName') ?? 'User';
  static Future<void> setUserName(String v) => _prefs.setString('userName', v);

  static String get primaryGoal => _prefs.getString('primaryGoal') ?? 'Stay productive';
  static Future<void> setPrimaryGoal(String v) => _prefs.setString('primaryGoal', v);

  static String get nextExamName => _prefs.getString('nextExamName') ?? 'Finals';
  static Future<void> setNextExamName(String v) => _prefs.setString('nextExamName', v);

  static DateTime get nextExamDate {
    final str = _prefs.getString('nextExamDate');
    return str != null ? DateTime.parse(str) : DateTime.now().add(const Duration(days: 7));
  }
  static Future<void> setNextExamDate(DateTime v) => _prefs.setString('nextExamDate', v.toIso8601String());

  static int get weeklyBudget => _prefs.getInt('weeklyBudget') ?? 2000;
  static Future<void> setWeeklyBudget(int v) => _prefs.setInt('weeklyBudget', v);

  // Budget type: 'daily', 'weekly', 'monthly', 'custom'
  static String get budgetType => _prefs.getString('budgetType') ?? 'weekly';
  static Future<void> setBudgetType(String v) => _prefs.setString('budgetType', v);

  // Custom budget period in days (only used when budgetType == 'custom')
  static int get customBudgetDays => _prefs.getInt('customBudgetDays') ?? 7;
  static Future<void> setCustomBudgetDays(int v) => _prefs.setInt('customBudgetDays', v);

  // Profile picture path (picked from gallery)
  static String get profileImagePath => _prefs.getString('profileImagePath') ?? '';
  static Future<void> setProfileImagePath(String v) => _prefs.setString('profileImagePath', v);
}
