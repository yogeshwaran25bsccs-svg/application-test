import 'dart:convert';

class Auction {
  const Auction({
    required this.id,
    required this.chitGroupId,
    required this.chitGroupName,
    required this.monthNumber,
    required this.date,
    required this.winnerMemberId,
    required this.winnerName,
    required this.bidAmount,
    required this.foremanCommission,
    required this.dividendPerMember,
    required this.payoutAmount,
  });

  final String id;
  final String chitGroupId;
  final String chitGroupName;
  final int monthNumber;
  final DateTime date;
  final String winnerMemberId;
  final String winnerName;
  final double bidAmount;
  final double foremanCommission;
  final double dividendPerMember;
  final double payoutAmount;

  Map<String, dynamic> toMap() => {
        'id': id,
        'chitGroupId': chitGroupId,
        'chitGroupName': chitGroupName,
        'monthNumber': monthNumber,
        'date': date.toIso8601String(),
        'winnerMemberId': winnerMemberId,
        'winnerName': winnerName,
        'bidAmount': bidAmount,
        'foremanCommission': foremanCommission,
        'dividendPerMember': dividendPerMember,
        'payoutAmount': payoutAmount,
      };

  factory Auction.fromMap(Map<String, dynamic> map) => Auction(
        id: map['id'] as String,
        chitGroupId: map['chitGroupId'] as String,
        chitGroupName: map['chitGroupName'] as String,
        monthNumber: (map['monthNumber'] as num).toInt(),
        date: DateTime.parse(map['date'] as String),
        winnerMemberId: map['winnerMemberId'] as String,
        winnerName: map['winnerName'] as String,
        bidAmount: (map['bidAmount'] as num).toDouble(),
        foremanCommission: (map['foremanCommission'] as num).toDouble(),
        dividendPerMember: (map['dividendPerMember'] as num).toDouble(),
        payoutAmount: (map['payoutAmount'] as num).toDouble(),
      );

  String toJson() => jsonEncode(toMap());
  factory Auction.fromJson(String source) =>
      Auction.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
