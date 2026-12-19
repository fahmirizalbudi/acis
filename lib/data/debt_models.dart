import 'wallet_dummy_data.dart';

enum DebtType { debt, receivable }

enum DebtPaymentStatus { unpaid, partiallyPaid, paid, overdue }

class DebtPaymentData {
  const DebtPaymentData({
    required this.id,
    required this.recordId,
    required this.amount,
    required this.note,
    required this.paidAtMs,
  });

  final String id;
  final String recordId;
  final int amount;
  final String note;
  final int paidAtMs;

  String get formattedAmount => 'Rp ${WalletDummyData.formatIdr(amount)}';
}

class DebtRecordData {
  const DebtRecordData({
    required this.id,
    required this.type,
    required this.personName,
    required this.originalAmount,
    required this.note,
    required this.createdAtMs,
    this.dueDateMs,
    this.payments = const [],
  });

  final String id;
  final DebtType type;
  final String personName;
  final int originalAmount;
  final String note;
  final int createdAtMs;
  final int? dueDateMs;
  final List<DebtPaymentData> payments;

  int get totalPaid => payments.fold(0, (sum, p) => sum + p.amount);

  int get remainingAmount {
    final diff = originalAmount - totalPaid;
    return diff < 0 ? 0 : diff;
  }

  DebtPaymentStatus get status {
    if (remainingAmount == 0) {
      return DebtPaymentStatus.paid;
    }
    if (dueDateMs != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final due = DateTime.fromMillisecondsSinceEpoch(dueDateMs!);
      final dueDay = DateTime(due.year, due.month, due.day);
      if (today.isAfter(dueDay)) {
        return DebtPaymentStatus.overdue;
      }
    }
    if (totalPaid > 0) {
      return DebtPaymentStatus.partiallyPaid;
    }
    return DebtPaymentStatus.unpaid;
  }

  String get typeLabel => type == DebtType.debt ? 'Hutang' : 'Piutang';

  String get statusLabel => switch (status) {
        DebtPaymentStatus.unpaid => 'Belum Bayar',
        DebtPaymentStatus.partiallyPaid => 'Sebagian',
        DebtPaymentStatus.paid => 'Lunas',
        DebtPaymentStatus.overdue => 'Jatuh Tempo',
      };

  DebtRecordData copyWith({
    DebtType? type,
    String? personName,
    int? originalAmount,
    String? note,
    int? dueDateMs,
    bool clearDueDate = false,
    List<DebtPaymentData>? payments,
  }) {
    return DebtRecordData(
      id: id,
      type: type ?? this.type,
      personName: personName ?? this.personName,
      originalAmount: originalAmount ?? this.originalAmount,
      note: note ?? this.note,
      createdAtMs: createdAtMs,
      dueDateMs: clearDueDate ? null : (dueDateMs ?? this.dueDateMs),
      payments: payments ?? this.payments,
    );
  }
}
