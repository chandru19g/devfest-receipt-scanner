/// A receipt image bundled with the app, for people without a camera.
class SampleReceipt {
  const SampleReceipt(this.id, this.title);

  /// File name without extension. Matches `assets/demo_responses/<id>.json`.
  final String id;
  final String title;

  String get assetPath => 'assets/receipts/$id.jpg';
}

const sampleReceipts = [
  SampleReceipt('cafe_bill', 'Café bill'),
  SampleReceipt('supermarket_bill', 'Supermarket'),
  SampleReceipt('restaurant_bill', 'Restaurant'),
  SampleReceipt('fuel_receipt', 'Fuel station'),
  SampleReceipt('faded_thermal', 'Faded (hard)'),
  SampleReceipt('not_a_receipt', 'Not a receipt'),
];
