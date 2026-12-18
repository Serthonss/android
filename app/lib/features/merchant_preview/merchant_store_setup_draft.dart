import 'package:flutter/material.dart';

/// Pickup settings retained only while the merchant preview remains open.
typedef MerchantStoreSetupDraft = ({
  TimeOfDay start,
  TimeOfDay end,
  String instructions,
});
