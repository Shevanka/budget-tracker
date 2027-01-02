import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/notification_logs.dart';

part 'notification_log_dao.g.dart';

@DriftAccessor(tables: [NotificationLogs])
class NotificationLogDao extends DatabaseAccessor<AppDatabase>
    with _$NotificationLogDaoMixin {
  NotificationLogDao(super.db);

  /// Normalizes DateTime fields in [entry] to UTC.
  NotificationLogsCompanion _normalizeUtc(NotificationLogsCompanion entry) {
    return entry.copyWith(
      receivedAt: entry.receivedAt.present
          ? Value(entry.receivedAt.value.toUtc())
          : const Value.absent(),
    );
  }

  /// Inserts a newly intercepted system notification log with UTC-normalized receivedAt.
  Future<int> insertLog(NotificationLogsCompanion entry) {
    return into(notificationLogs).insert(_normalizeUtc(entry));
  }

  /// Inserts [entry] unless a log with the same id already exists.
  /// Returns the new row, or `null` when it was already there.
  Future<NotificationLog?> insertLogIfNew(NotificationLogsCompanion entry) {
    return into(notificationLogs).insertReturningOrNull(
      _normalizeUtc(entry),
      mode: InsertMode.insertOrIgnore,
    );
  }

  /// Fetches a notification log by id.
  Future<NotificationLog?> getLogById(String id) {
    return (select(notificationLogs)..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
  }

  /// Fetches unparsed notification logs ordered by receivedAt descending.
  Future<List<NotificationLog>> getUnparsedLogs() {
    return (select(notificationLogs)
          ..where((tbl) => tbl.parsed.equals(false))
          ..orderBy([
            (tbl) => OrderingTerm(
                expression: tbl.receivedAt, mode: OrderingMode.desc),
          ]))
        .get();
  }

  /// Streams unparsed notification logs.
  Stream<List<NotificationLog>> watchUnparsedLogs() {
    return (select(notificationLogs)
          ..where((tbl) => tbl.parsed.equals(false))
          ..orderBy([
            (tbl) => OrderingTerm(
                expression: tbl.receivedAt, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Fetches all notification logs ordered by receivedAt descending.
  Future<List<NotificationLog>> getAllLogs({int limit = 50}) {
    final query = select(notificationLogs)
      ..orderBy([
        (tbl) => OrderingTerm(
            expression: tbl.receivedAt, mode: OrderingMode.desc),
      ]);
    if (limit > 0) {
      query.limit(limit);
    }
    return query.get();
  }

  /// Streams all notification logs ordered by receivedAt descending.
  Stream<List<NotificationLog>> watchAllLogs({int limit = 50}) {
    final query = select(notificationLogs)
      ..orderBy([
        (tbl) => OrderingTerm(
            expression: tbl.receivedAt, mode: OrderingMode.desc),
      ]);
    if (limit > 0) {
      query.limit(limit);
    }
    return query.watch();
  }

  /// Marks a log as parsed and links it to the confirmed transaction ID.
  Future<int> markAsParsed(String logId, String transactionId) {
    return (update(notificationLogs)..where((tbl) => tbl.id.equals(logId)))
        .write(
      NotificationLogsCompanion(
        parsed: const Value(true),
        transactionId: Value(transactionId),
      ),
    );
  }

  /// Marks a log as handled without creating a transaction from it.
  ///
  /// The row is kept because Android keeps reporting the notification until the
  /// user clears it; without the row it would show up as a new draft again.
  Future<int> dismissLog(String id) {
    return (update(notificationLogs)..where((tbl) => tbl.id.equals(id)))
        .write(const NotificationLogsCompanion(parsed: Value(true)));
  }

  /// Detaches logs from a transaction that is about to be deleted.
  Future<int> unlinkTransaction(String transactionId) {
    return (update(notificationLogs)
          ..where((tbl) => tbl.transactionId.equals(transactionId)))
        .write(const NotificationLogsCompanion(transactionId: Value(null)));
  }

  /// Erases the text of handled logs received before [cutoff].
  ///
  /// The rows stay, because their id is what identifies a repeated read of the
  /// same notification.
  Future<int> eraseHandledTextBefore(DateTime cutoff) {
    return (update(notificationLogs)
          ..where(
            (tbl) =>
                tbl.parsed.equals(true) &
                tbl.receivedAt.isSmallerThanValue(cutoff.toUtc()),
          ))
        .write(
      const NotificationLogsCompanion(title: Value(null), body: Value(null)),
    );
  }

  /// Deletes a notification log.
  Future<int> deleteLog(String id) {
    return (delete(notificationLogs)..where((tbl) => tbl.id.equals(id))).go();
  }
}
