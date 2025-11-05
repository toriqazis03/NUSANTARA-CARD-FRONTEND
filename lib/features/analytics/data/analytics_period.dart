enum AnalyticsPeriod {
  today('today', 'Hari Ini'),
  week('week', 'Minggu Ini'),
  month('month', 'Bulan Ini'),
  year('year', 'Tahun Ini');

  const AnalyticsPeriod(this.value, this.displayName);

  final String value;
  final String displayName;

  static AnalyticsPeriod fromString(String value) {
    return AnalyticsPeriod.values.firstWhere(
      (period) => period.value == value,
      orElse: () => AnalyticsPeriod.month,
    );
  }

  @override
  String toString() => value;
}