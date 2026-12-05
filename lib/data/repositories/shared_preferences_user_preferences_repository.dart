import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/flow_cash_preferences.dart';
import '../../domain/repositories/user_preferences_repository.dart';

class SharedPreferencesUserPreferencesRepository
    implements UserPreferencesRepository {
  static const _debtRemindersKey = 'debt_reminders_enabled';
  static const _activitySummaryKey = 'activity_summary_enabled';

  @override
  Future<FlowCashPreferences> load() async {
    final preferences = await SharedPreferences.getInstance();
    return FlowCashPreferences(
      debtRemindersEnabled: preferences.getBool(_debtRemindersKey) ?? true,
      activitySummaryEnabled: preferences.getBool(_activitySummaryKey) ?? false,
    );
  }

  @override
  Future<void> save(FlowCashPreferences value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_debtRemindersKey, value.debtRemindersEnabled);
    await preferences.setBool(
      _activitySummaryKey,
      value.activitySummaryEnabled,
    );
  }
}
