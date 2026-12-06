abstract interface class AppClock {
  DateTime nowUtc();
  DateTime nowLocal();
}

final class SystemAppClock implements AppClock {
  const SystemAppClock();
  @override
  DateTime nowUtc() => nowLocal().toUtc();
  @override
  DateTime nowLocal() => DateTime.now();
}

final class FixedAppClock implements AppClock {
  const FixedAppClock(this.instant);
  final DateTime instant;
  @override
  DateTime nowUtc() => instant.toUtc();
  @override
  DateTime nowLocal() => instant.toLocal();
}
