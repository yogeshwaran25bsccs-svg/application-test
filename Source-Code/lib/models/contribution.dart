import 'dart:convert';

enum PaymentStatus { paid, pending, overdue }

class Contribution {
  const Contribution({
    required this.id,
    required this.chitGroupId,
    required this.memberId,
    required this.memberName,
    required this.monthNumber,
    required this.amount,
    required this.dueDate,
    this.paidDate,
    this.status = PaymentStatus.pending,
  });

  final String id;
  final String chitGroupId;
  final String memberId;
  final String memberName;
  final int monthNumber;
  final double amount;
  final DateTime dueDate;
  final DateTime? paidDate;
  final PaymentStatus status;

  Contribution copyWith({
    DateTime? paidDate,
    PaymentStatus? status,
  }) {
    return Contribution(
      id: id,
      chitGroupId: chitGroupId,
      memberId: memberId,
      memberName: memberName,
      monthNumber: monthNumber,
      amount: amount,
      dueDate: dueDate,
      paidDate: paidDate ?? this.paidDate,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'chitGroupId': chitGroupId,
        'memberId': memberId,
        'memberName': memberName,
        'monthNumber': monthNumber,
        'amount': amount,
        'dueDate': dueDate.toIso8601String(),
        'paidDate': paidDate?.toIso8601String(),
        'status': status.name,
      };

  factory Contribution.fromMap(Map<String, dynamic> map) => Contribution(
        id: map['id'] as String,
        chitGroupId: map['chitGroupId'] as String,
        memberId: map['memberId'] as String,
        memberName: map['memberName'] as String,
        monthNumber: (map['monthNumber'] as num).toInt(),
        amount: (map['amount'] as num).toDouble(),
        dueDate: DateTime.parse(map['dueDate'] as String),
        paidDate: map['paidDate'] != null
            ? DateTime.parse(map['paidDate'] as String)
            : null,
        status: PaymentStatus.values.firstWhere(
          (e) => e.name == map['status'],
          orElse: () => PaymentStatus.pending,
        ),
      );

  String toJson() => jsonEncode(toMap());
  factory Contribution.fromJson(String source) =>
      Contribution.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
