import 'dart:convert';

enum ChitStatus { active, completed, upcoming }

class ChitGroup {
  const ChitGroup({
    required this.id,
    required this.name,
    required this.totalAmount,
    required this.memberCount,
    required this.durationMonths,
    required this.commissionPercent,
    required this.startDate,
    this.currentMonth = 1,
    this.status = ChitStatus.active,
  });

  final String id;
  final String name;
  final double totalAmount;
  final int memberCount;
  final int durationMonths;
  final double commissionPercent;
  final DateTime startDate;
  final int currentMonth;
  final ChitStatus status;

  double get monthlyContribution =>
      durationMonths > 0 ? totalAmount / durationMonths : 0;

  double get progress =>
      durationMonths > 0 ? (currentMonth / durationMonths).clamp(0.0, 1.0) : 0;

  double get foremanCommission => totalAmount * (commissionPercent / 100);

  ChitGroup copyWith({
    String? id,
    String? name,
    double? totalAmount,
    int? memberCount,
    int? durationMonths,
    double? commissionPercent,
    DateTime? startDate,
    int? currentMonth,
    ChitStatus? status,
  }) {
    return ChitGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      totalAmount: totalAmount ?? this.totalAmount,
      memberCount: memberCount ?? this.memberCount,
      durationMonths: durationMonths ?? this.durationMonths,
      commissionPercent: commissionPercent ?? this.commissionPercent,
      startDate: startDate ?? this.startDate,
      currentMonth: currentMonth ?? this.currentMonth,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'totalAmount': totalAmount,
        'memberCount': memberCount,
        'durationMonths': durationMonths,
        'commissionPercent': commissionPercent,
        'startDate': startDate.toIso8601String(),
        'currentMonth': currentMonth,
        'status': status.name,
      };

  factory ChitGroup.fromMap(Map<String, dynamic> map) => ChitGroup(
        id: map['id'] as String,
        name: map['name'] as String,
        totalAmount: (map['totalAmount'] as num).toDouble(),
        memberCount: (map['memberCount'] as num).toInt(),
        durationMonths: (map['durationMonths'] as num).toInt(),
        commissionPercent: (map['commissionPercent'] as num).toDouble(),
        startDate: DateTime.parse(map['startDate'] as String),
        currentMonth: (map['currentMonth'] as num?)?.toInt() ?? 1,
        status: ChitStatus.values.firstWhere(
          (e) => e.name == map['status'],
          orElse: () => ChitStatus.active,
        ),
      );

  String toJson() => jsonEncode(toMap());
  factory ChitGroup.fromJson(String source) =>
      ChitGroup.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
