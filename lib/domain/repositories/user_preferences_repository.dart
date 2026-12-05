import '../entities/flow_cash_preferences.dart';

abstract interface class UserPreferencesRepository {
  Future<FlowCashPreferences> load();

  Future<void> save(FlowCashPreferences preferences);
}
