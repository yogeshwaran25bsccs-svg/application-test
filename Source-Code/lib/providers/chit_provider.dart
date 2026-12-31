import 'package:flutter/foundation.dart';

import '../models/auction.dart';
import '../models/chit_group.dart';
import '../models/contribution.dart';
import '../models/member.dart';
import '../services/chit_calculator.dart';
import '../services/storage_service.dart';

class ChitProvider extends ChangeNotifier {
  ChitProvider({StorageService? storageService})
      : _storage = storageService ?? StorageService();

  final StorageService _storage;

  List<ChitGroup> _groups = [];
  List<Member> _members = [];
  List<Contribution> _contributions = [];
  List<Auction> _auctions = [];
  bool _loaded = false;

  bool get loaded => _loaded;
  List<ChitGroup> get groups => List.unmodifiable(_groups);
  List<Member> get members => List.unmodifiable(_members);
  List<Contribution> get contributions => List.unmodifiable(_contributions);
  List<Auction> get auctions => List.unmodifiable(_auctions);

  double get totalPoolValue =>
      _groups.fold(0.0, (sum, g) => sum + g.totalAmount);

  int get activeGroupCount =>
      _groups.where((g) => g.status == ChitStatus.active).length;

  double get collectedThisMonth => _contributions
      .where((c) => c.status == PaymentStatus.paid)
      .fold(0.0, (sum, c) => sum + c.amount);

  double get pendingDues => _contributions
      .where((c) => c.status != PaymentStatus.paid)
      .fold(0.0, (sum, c) => sum + c.amount);

  int get overdueCount =>
      _contributions.where((c) => c.status == PaymentStatus.overdue).length;

  List<Contribution> contributionsForGroup(String groupId) =>
      _contributions.where((c) => c.chitGroupId == groupId).toList();

  List<Auction> auctionsForGroup(String groupId) =>
      _auctions.where((a) => a.chitGroupId == groupId).toList()
        ..sort((a, b) => b.monthNumber.compareTo(a.monthNumber));

  Future<void> load() async {
    final snapshot = await _storage.loadAll();
    _groups = snapshot.groups;
    _members = snapshot.members;
    _contributions = snapshot.contributions;
    _auctions = snapshot.auctions;
    _loaded = true;
    notifyListeners();
  }

  void loadSeedImmediately() {
    final snapshot = StorageService.seedData();
    _groups = snapshot.groups;
    _members = snapshot.members;
    _contributions = snapshot.contributions;
    _auctions = snapshot.auctions;
    _loaded = true;
    notifyListeners();
  }

  Future<void> addGroup({
    required String name,
    required double totalAmount,
    required int memberCount,
    required int durationMonths,
    required double commissionPercent,
  }) async {
    final group = ChitGroup(
      id: 'g-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      totalAmount: totalAmount,
      memberCount: memberCount,
      durationMonths: durationMonths,
      commissionPercent: commissionPercent,
      startDate: DateTime.now(),
      currentMonth: 1,
      status: ChitStatus.active,
    );
    _groups.insert(0, group);
    notifyListeners();
    await _persist();
  }

  Future<void> updateGroup({
    required String groupId,
    required String name,
    required double totalAmount,
    required int memberCount,
    required int durationMonths,
    required double commissionPercent,
  }) async {
    final idx = _groups.indexWhere((g) => g.id == groupId);
    if (idx == -1) return;
    final current = _groups[idx];
    _groups[idx] = current.copyWith(
      name: name.trim(),
      totalAmount: totalAmount,
      memberCount: memberCount,
      durationMonths: durationMonths,
      commissionPercent: commissionPercent,
      currentMonth: current.currentMonth.clamp(1, durationMonths),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> deleteGroup(String groupId) async {
    _groups.removeWhere((g) => g.id == groupId);
    _contributions.removeWhere((c) => c.chitGroupId == groupId);
    _auctions.removeWhere((a) => a.chitGroupId == groupId);
    notifyListeners();
    await _persist();
  }

  Future<void> addMember({
    required String name,
    required String phone,
    String email = '',
  }) async {
    final member = Member(
      id: 'm-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
      joinedDate: DateTime.now(),
    );
    _members.insert(0, member);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleContributionStatus(String contributionId) async {
    final idx = _contributions.indexWhere((c) => c.id == contributionId);
    if (idx == -1) return;
    final current = _contributions[idx];
    final isPaid = current.status == PaymentStatus.paid;
    _contributions[idx] = current.copyWith(
      status: isPaid ? PaymentStatus.pending : PaymentStatus.paid,
      paidDate: isPaid ? null : DateTime.now(),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> recordPayment({
    required ChitGroup group,
    required Member member,
    required int monthNumber,
    required double amount,
    PaymentStatus status = PaymentStatus.paid,
  }) async {
    final existingIdx = _contributions.indexWhere(
      (c) =>
          c.chitGroupId == group.id &&
          c.memberId == member.id &&
          c.monthNumber == monthNumber,
    );
    final now = DateTime.now();
    if (existingIdx != -1) {
      _contributions[existingIdx] = _contributions[existingIdx].copyWith(
        status: status,
        paidDate: status == PaymentStatus.paid ? now : null,
      );
    } else {
      _contributions.insert(
        0,
        Contribution(
          id: 'c-${now.millisecondsSinceEpoch}',
          chitGroupId: group.id,
          memberId: member.id,
          memberName: member.name,
          monthNumber: monthNumber,
          amount: amount,
          dueDate: DateTime(now.year, now.month, 10),
          paidDate: status == PaymentStatus.paid ? now : null,
          status: status,
        ),
      );
    }
    notifyListeners();
    await _persist();
  }

  Future<void> recordAuction({
    required ChitGroup group,
    required Member winner,
    required double bidAmount,
  }) async {
    final commission = ChitCalculator.calculateCommission(
      totalAmount: group.totalAmount,
      commissionPercent: group.commissionPercent,
    );
    final dividend = ChitCalculator.calculateDividendPerMember(
      bidAmount: bidAmount,
      commission: commission,
      memberCount: group.memberCount,
    );
    final payout = ChitCalculator.calculateWinnerPayout(
      totalAmount: group.totalAmount,
      bidAmount: bidAmount,
    );

    final auction = Auction(
      id: 'a-${DateTime.now().millisecondsSinceEpoch}',
      chitGroupId: group.id,
      chitGroupName: group.name,
      monthNumber: group.currentMonth,
      date: DateTime.now(),
      winnerMemberId: winner.id,
      winnerName: winner.name,
      bidAmount: bidAmount,
      foremanCommission: commission,
      dividendPerMember: dividend,
      payoutAmount: payout,
    );

    _auctions.insert(0, auction);
    final gIdx = _groups.indexWhere((g) => g.id == group.id);
    if (gIdx != -1) {
      final nextMonth = (group.currentMonth + 1).clamp(1, group.durationMonths);
      _groups[gIdx] = group.copyWith(
        currentMonth: nextMonth,
        status: group.currentMonth >= group.durationMonths
            ? ChitStatus.completed
            : ChitStatus.active,
      );
    }
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    await _storage.saveAll(
      ChitDataSnapshot(
        groups: _groups,
        members: _members,
        contributions: _contributions,
        auctions: _auctions,
      ),
    );
  }

  Future<String> createBackup() async {
    return _storage.exportBackupJson(
      ChitDataSnapshot(
        groups: _groups,
        members: _members,
        contributions: _contributions,
        auctions: _auctions,
      ),
    );
  }

  Future<DateTime?> getLastBackupTime() => _storage.getLastBackupTime();

  Future<String?> getSavedBackupJson() => _storage.getSavedBackupJson();

  Future<void> restoreFromJson(String jsonString) async {
    final snapshot = await _storage.restoreBackupJson(jsonString);
    _groups = snapshot.groups;
    _members = snapshot.members;
    _contributions = snapshot.contributions;
    _auctions = snapshot.auctions;
    _loaded = true;
    notifyListeners();
  }

  Future<void> resetToDemoData() async {
    final seeded = StorageService.seedData();
    _groups = seeded.groups;
    _members = seeded.members;
    _contributions = seeded.contributions;
    _auctions = seeded.auctions;
    notifyListeners();
    await _persist();
  }
}
