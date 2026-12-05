class FlowCashPreferences {
  const FlowCashPreferences({
    this.debtRemindersEnabled = true,
    this.activitySummaryEnabled = false,
  });

  final bool debtRemindersEnabled;
  final bool activitySummaryEnabled;

  FlowCashPreferences copyWith({
    bool? debtRemindersEnabled,
    bool? activitySummaryEnabled,
  }) => FlowCashPreferences(
    debtRemindersEnabled: debtRemindersEnabled ?? this.debtRemindersEnabled,
    activitySummaryEnabled:
        activitySummaryEnabled ?? this.activitySummaryEnabled,
  );
}
