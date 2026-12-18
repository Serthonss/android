import 'package:flutter/material.dart' show TimeOfDay;

/// A new example batch. Nothing here is copied from prior stock or timing.
class MerchantOfferCopyDraft {
  /// A blank draft can be saved in the open Surplus session.
  const new({this.quantity = '', this.days = const {}, this.clocks = const {}});

  /// Unsent example quantity; this is not an inventory count.
  final String quantity;

  /// Example dates explicitly entered in this session.
  final Map<MerchantCopyDay, DateTime> days;

  /// Example times explicitly entered in this session.
  final Map<MerchantCopyClock, TimeOfDay> clocks;

  /// Checks form completeness and WIB chronology only, not food safety.
  MerchantCopyIssue? get issue {
    final count = int.tryParse(quantity.trim(), radix: 10);
    final preparedDay = days[MerchantCopyDay.prepared];
    final times = (
      prepared: _onDay(preparedDay, clocks[MerchantCopyClock.prepared]),
      limit: _onDay(
        days[MerchantCopyDay.limit],
        clocks[MerchantCopyClock.limit],
      ),
      start: _onDay(preparedDay, clocks[MerchantCopyClock.pickupStart]),
      end: _onDay(preparedDay, clocks[MerchantCopyClock.pickupEnd]),
    );

    if (times
        case (
          :final DateTime prepared,
          :final DateTime limit,
          :final DateTime start,
          :final DateTime end,
        )
        when count != null && count > 0) {
      if (!limit.isAfter(prepared)) return MerchantCopyIssue.limit;
      if (!end.isAfter(start)) return MerchantCopyIssue.pickupOrder;
      if (start.isBefore(prepared) || end.isAfter(limit)) {
        return MerchantCopyIssue.pickupBounds;
      }
      return null;
    }
    return MerchantCopyIssue.incomplete;
  }
}

/// Display-only attributes that can be copied from the closed offer example.
abstract final class MerchantCopyExample {
  /// Illustrative normal price in whole rupiah.
  static const normalRupiah = 30000;

  /// Illustrative surplus price in whole rupiah.
  static const surplusRupiah = 15000;
}

/// Available date fields for the example, not eligibility dates.
enum MerchantCopyDay {
  /// Example day of preparation.
  prepared,

  /// Example day for the seller-entered limit.
  limit,
}

/// Local clock fields; the example labels pickup in WIB.
enum MerchantCopyClock {
  /// Example time of preparation.
  prepared,

  /// Example seller-entered time limit.
  limit,

  /// Example pickup start on [MerchantCopyDay.prepared].
  pickupStart,

  /// Example pickup end on [MerchantCopyDay.prepared].
  pickupEnd,
}

/// Local consistency issues, not product or food-safety decisions.
enum MerchantCopyIssue {
  /// Quantity is missing or invalid, or a date or time is missing.
  incomplete,

  /// The example limit must follow the example preparation time.
  limit,

  /// The example pickup end must follow the start.
  pickupOrder,

  /// The example pickup window must fit inside the supplied dates and times.
  pickupBounds,
}

DateTime? _onDay(DateTime? day, TimeOfDay? clock) {
  if (day == null || clock == null) return null;
  // Use civil values for comparison; the device timezone is not consulted.
  return DateTime.utc(day.year, day.month, day.day, clock.hour, clock.minute);
}
