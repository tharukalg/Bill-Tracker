class BillModel {
  final String id;
  final String inventoryItem;
  final double amount;
  final DateTime date;
  final String contactNumber;
  final String remark;

  BillModel({
    required this.id,
    required this.inventoryItem,
    required this.amount,
    required this.date,
    required this.contactNumber,
    required this.remark,
  });

  factory BillModel.fromJson(Map<String, dynamic> json) {
    return BillModel(
      id: json['id'].toString(),
      // Fix: Cast as String? before using ??
      inventoryItem: (json['inventory_item'] as String?) ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      // Fix: Cast as String before parsing
      date: DateTime.parse(json['bill_date'] as String),
      contactNumber: (json['contact_number'] as String?) ?? '',
      remark: (json['remark'] as String?) ?? '',
    );
  }
}