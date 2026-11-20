import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// New random ID for user records, so they stay unique across phones (sync).
String newId() => _uuid.v4();

/// Columns every synced record carries (SRS 6.4, FR-SYNC-3).
///
/// Records are never hard-deleted while sync may need them: set [deleted]
/// instead, so the deletion can sync as a tombstone.
mixin SyncColumns on Table {
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
}

/// Check for a calendar-day column (meal dates, session dates, goal start).
///
/// Days are stored as 'YYYY-MM-DD' text, so they never shift with time zones
/// and read clearly in exports. SQLite's `date()` returns its input unchanged
/// only for a real day in that form ('2026-02-30' and '19/11/2026' fail).
/// `IS` rather than `=` so a bad value can't slip through as NULL; a NULL in a
/// nullable column still passes.
Expression<bool> isIsoDate(TextColumn column) =>
    FunctionCallExpression<String>('date', [column]).isExp(column);
