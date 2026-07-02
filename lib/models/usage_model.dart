class UsageModel {
  final String accountNumber;
  final String month;
  final String year;
  final double unitsUsed;
  final double billAmount;
  final String? meterNumber;
  final String? customerName;

  UsageModel({
    required this.accountNumber,
    required this.month,
    required this.year,
    required this.unitsUsed,
    required this.billAmount,
    this.meterNumber,
    this.customerName,
  });

  // Firestore document কে UsageModel এ convert করা হচ্ছে
  factory UsageModel.fromMap(Map<String, dynamic> map) {
    return UsageModel(
      accountNumber: map['accountNumber'] ?? '',
      month: map['month'] ?? '',
      year: map['year'] ?? '',
      unitsUsed: (map['unitsUsed'] ?? 0).toDouble(),
      billAmount: (map['billAmount'] ?? 0).toDouble(),
      meterNumber: map['meterNumber'],
      customerName: map['customerName'],
    );
  }
}