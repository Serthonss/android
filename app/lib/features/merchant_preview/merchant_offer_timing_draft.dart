import 'package:flutter/material.dart' show TimeOfDay;

/// In-memory inputs for the merchant time and storage example only.
class MerchantOfferTimingDraft {
  /// Records form inputs without storing them or certifying food safety.
  const new({
    this.preparedDay,
    this.preparedTime,
    this.limitDay,
    this.limitTime,
    this.pickupStart,
    this.pickupEnd,
    this.storage,
    this.storeNote = '',
    this.customerNote = '',
  });

  /// Example preparation calendar day.
  final DateTime? preparedDay;

  /// Example preparation clock time (WIB).
  final TimeOfDay? preparedTime;

  /// Example consumption-limit calendar day.
  final DateTime? limitDay;

  /// Example consumption-limit clock time (WIB).
  final TimeOfDay? limitTime;

  /// Example pickup start on [preparedDay], in WIB.
  final TimeOfDay? pickupStart;

  /// Example pickup end on [preparedDay], in WIB.
  final TimeOfDay? pickupEnd;

  /// Seller-selected example storage label; not an approved condition.
  final MerchantOfferStorageExample? storage;

  /// Optional, unsent example note for the store.
  final String storeNote;

  /// Optional, unsent example note after pickup.
  final String customerNote;

  /// Returns the first form inconsistency, or null for a complete example.
  ///
  /// This checks an internally consistent preview, not food safety or
  /// eligibility. Pickup starts and ends on the preparation calendar day.
  MerchantOfferTimingIssue? get issue {
    final day = preparedDay;
    final times = (
      prepared: _onDay(day, preparedTime),
      limit: _onDay(limitDay, limitTime),
      start: _onDay(day, pickupStart),
      end: _onDay(day, pickupEnd),
    );
    if (times
        case (
          :final DateTime prepared,
          :final DateTime limit,
          :final DateTime start,
          :final DateTime end,
        )
        when storage != null) {
      if (!limit.isAfter(prepared)) return MerchantOfferTimingIssue.limitOrder;
      if (!end.isAfter(start)) return MerchantOfferTimingIssue.pickupOrder;
      if (start.isBefore(prepared) || end.isAfter(limit)) {
        return MerchantOfferTimingIssue.pickupBounds;
      }
      return null;
    }
    return MerchantOfferTimingIssue.incomplete;
  }
}

/// Illustrative storage choices, not temperatures or recommendations.
enum MerchantOfferStorageExample {
  /// Example chilled category.
  chilled,

  /// Example frozen category.
  frozen,

  /// Example room-temperature category.
  room,

  /// The example storage condition has not been described.
  unknown,
}

/// Reasons a local preview cannot proceed.
enum MerchantOfferTimingIssue {
  /// A date, time, or storage label is missing.
  incomplete,

  /// The example limit is not later than preparation.
  limitOrder,

  /// The example pickup end is not later than its start.
  pickupOrder,

  /// The example pickup is outside preparation and consumption limit.
  pickupBounds,
}

DateTime? _onDay(DateTime? day, TimeOfDay? clock) {
  if (day == null || clock == null) return null;

  // All entries share WIB; UTC arithmetic compares civil values without
  // applying the device's timezone or treating them as real timestamps.
  return DateTime.utc(day.year, day.month, day.day, clock.hour, clock.minute);
}
