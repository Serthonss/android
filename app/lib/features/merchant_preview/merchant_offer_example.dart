/// An illustrative listing already shown in the merchant Surplus preview.
enum MerchantOfferExample {
  /// Cream-filled croissant sample.
  croissant(15000, 30000, 3, 4),

  /// Chocolate-filled bun sample.
  chocolate(10000, 20000, 5, 2);

  new(
    this.priceRupiah,
    this.originalPriceRupiah,
    this.available,
    this.reserved,
  );

  /// Current example price in whole rupiah.
  final int priceRupiah;

  /// Original example price in whole rupiah.
  final int originalPriceRupiah;

  /// Illustrative quantity available; never an inventory record.
  final int available;

  /// Illustrative quantity reserved; never an order record.
  final int reserved;
}
