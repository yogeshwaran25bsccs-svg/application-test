import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/auction.dart';
import '../models/chit_group.dart';
import '../models/contribution.dart';
import '../models/member.dart';

class ChitDataSnapshot {
  const ChitDataSnapshot({
    required this.groups,
    required this.members,
    required this.contributions,
    required this.auctions,
  });

  final List<ChitGroup> groups;
  final List<Member> members;
  final List<Contribution> contributions;
  final List<Auction> auctions;
}

class StorageService {
  static const _groupsKey = 'chit_track_groups_v1';
  static const _membersKey = 'chit_track_members_v1';
  static const _contributionsKey = 'chit_track_contributions_v1';
  static const _auctionsKey = 'chit_track_auctions_v1';
  static const _lastBackupKey = 'chit_track_last_backup_v1';
  static const _backupSnapshotKey = 'chit_track_backup_snapshot_v1';

  Future<ChitDataSnapshot> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final groupsRaw = prefs.getString(_groupsKey);
    if (groupsRaw == null) {
      final seeded = seedData();
      await saveAll(seeded);
      return seeded;
    }

    final groups = (jsonDecode(groupsRaw) as List<dynamic>)
        .map((e) => ChitGroup.fromMap(e as Map<String, dynamic>))
        .toList();
    final members = (jsonDecode(prefs.getString(_membersKey) ?? '[]') as List<dynamic>)
        .map((e) => Member.fromMap(e as Map<String, dynamic>))
        .toList();
    final contributions = (jsonDecode(prefs.getString(_contributionsKey) ?? '[]') as List<dynamic>)
        .map((e) => Contribution.fromMap(e as Map<String, dynamic>))
        .toList();
    final auctions = (jsonDecode(prefs.getString(_auctionsKey) ?? '[]') as List<dynamic>)
        .map((e) => Auction.fromMap(e as Map<String, dynamic>))
        .toList();

    return ChitDataSnapshot(
      groups: groups,
      members: members,
      contributions: contributions,
      auctions: auctions,
    );
  }

  Future<void> saveAll(ChitDataSnapshot data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _groupsKey,
      jsonEncode(data.groups.map((e) => e.toMap()).toList()),
    );
    await prefs.setString(
      _membersKey,
      jsonEncode(data.members.map((e) => e.toMap()).toList()),
    );
    await prefs.setString(
      _contributionsKey,
      jsonEncode(data.contributions.map((e) => e.toMap()).toList()),
    );
    await prefs.setString(
      _auctionsKey,
      jsonEncode(data.auctions.map((e) => e.toMap()).toList()),
    );
  }

  Future<String> exportBackupJson(ChitDataSnapshot data) async {
    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'groups': data.groups.map((e) => e.toMap()).toList(),
      'members': data.members.map((e) => e.toMap()).toList(),
      'contributions': data.contributions.map((e) => e.toMap()).toList(),
      'auctions': data.auctions.map((e) => e.toMap()).toList(),
    };
    final jsonString = const JsonEncoder.withIndent('  ').convert(payload);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_backupSnapshotKey, jsonString);
    await prefs.setString(_lastBackupKey, payload['exportedAt'] as String);
    return jsonString;
  }

  Future<DateTime?> getLastBackupTime() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastBackupKey);
    return raw != null ? DateTime.tryParse(raw) : null;
  }

  Future<String?> getSavedBackupJson() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_backupSnapshotKey);
  }

  Future<ChitDataSnapshot> restoreBackupJson(String jsonString) async {
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    final groups = (decoded['groups'] as List<dynamic>? ?? [])
        .map((e) => ChitGroup.fromMap(e as Map<String, dynamic>))
        .toList();
    final members = (decoded['members'] as List<dynamic>? ?? [])
        .map((e) => Member.fromMap(e as Map<String, dynamic>))
        .toList();
    final contributions = (decoded['contributions'] as List<dynamic>? ?? [])
        .map((e) => Contribution.fromMap(e as Map<String, dynamic>))
        .toList();
    final auctions = (decoded['auctions'] as List<dynamic>? ?? [])
        .map((e) => Auction.fromMap(e as Map<String, dynamic>))
        .toList();

    final snapshot = ChitDataSnapshot(
      groups: groups,
      members: members,
      contributions: contributions,
      auctions: auctions,
    );
    await saveAll(snapshot);
    return snapshot;
  }

  static ChitDataSnapshot seedData() {
    final now = DateTime.now();
    final members = [
      Member(id: 'm1', name: 'Arjun Nair', phone: '9876543210', email: 'arjun@example.com', joinedDate: now.subtract(const Duration(days: 220))),
      Member(id: 'm2', name: 'Priya Sharma', phone: '9876543211', email: 'priya@example.com', joinedDate: now.subtract(const Duration(days: 220))),
      Member(id: 'm3', name: 'Karthik Raj', phone: '9876543212', email: 'karthik@example.com', joinedDate: now.subtract(const Duration(days: 190))),
      Member(id: 'm4', name: 'Meera Menon', phone: '9876543213', email: 'meera@example.com', joinedDate: now.subtract(const Duration(days: 180))),
      Member(id: 'm5', name: 'Suresh Babu', phone: '9876543214', email: 'suresh@example.com', joinedDate: now.subtract(const Duration(days: 150))),
      Member(id: 'm6', name: 'Divya Iyer', phone: '9876543215', email: 'divya@example.com', joinedDate: now.subtract(const Duration(days: 120))),
    ];

    final groups = [
      ChitGroup(
        id: 'g1',
        name: 'Golden Harvest 1L',
        totalAmount: 100000,
        memberCount: 20,
        durationMonths: 20,
        commissionPercent: 5,
        startDate: DateTime(now.year, now.month - 6, 1),
        currentMonth: 7,
        status: ChitStatus.active,
      ),
      ChitGroup(
        id: 'g2',
        name: 'Family Savings 50K',
        totalAmount: 50000,
        memberCount: 10,
        durationMonths: 10,
        commissionPercent: 4,
        startDate: DateTime(now.year, now.month - 3, 5),
        currentMonth: 4,
        status: ChitStatus.active,
      ),
      ChitGroup(
        id: 'g3',
        name: 'Business Booster 2.5L',
        totalAmount: 250000,
        memberCount: 25,
        durationMonths: 25,
        commissionPercent: 5,
        startDate: DateTime(now.year, now.month - 1, 10),
        currentMonth: 2,
        status: ChitStatus.active,
      ),
    ];

    final contributions = <Contribution>[
      for (final m in members.take(4))
        Contribution(
          id: 'c-g1-${m.id}',
          chitGroupId: 'g1',
          memberId: m.id,
          memberName: m.name,
          monthNumber: 7,
          amount: 5000,
          dueDate: DateTime(now.year, now.month, 10),
          paidDate: m.id == 'm1' || m.id == 'm2' ? DateTime(now.year, now.month, 6) : null,
          status: m.id == 'm1' || m.id == 'm2'
              ? PaymentStatus.paid
              : (m.id == 'm3' ? PaymentStatus.pending : PaymentStatus.overdue),
        ),
      for (final m in members.skip(1).take(4))
        Contribution(
          id: 'c-g2-${m.id}',
          chitGroupId: 'g2',
          memberId: m.id,
          memberName: m.name,
          monthNumber: 4,
          amount: 5000,
          dueDate: DateTime(now.year, now.month, 12),
          paidDate: m.id == 'm2' || m.id == 'm4' ? DateTime(now.year, now.month, 8) : null,
          status: m.id == 'm2' || m.id == 'm4' ? PaymentStatus.paid : PaymentStatus.pending,
        ),
    ];

    final auctions = [
      Auction(
        id: 'a1',
        chitGroupId: 'g1',
        chitGroupName: 'Golden Harvest 1L',
        monthNumber: 6,
        date: DateTime(now.year, now.month - 1, 15),
        winnerMemberId: 'm2',
        winnerName: 'Priya Sharma',
        bidAmount: 15000,
        foremanCommission: 5000,
        dividendPerMember: 500,
        payoutAmount: 85000,
      ),
      Auction(
        id: 'a2',
        chitGroupId: 'g2',
        chitGroupName: 'Family Savings 50K',
        monthNumber: 3,
        date: DateTime(now.year, now.month - 1, 18),
        winnerMemberId: 'm5',
        winnerName: 'Suresh Babu',
        bidAmount: 6000,
        foremanCommission: 2000,
        dividendPerMember: 400,
        payoutAmount: 44000,
      ),
    ];

    return ChitDataSnapshot(
      groups: groups,
      members: members,
      contributions: contributions,
      auctions: auctions,
    );
  }
}
