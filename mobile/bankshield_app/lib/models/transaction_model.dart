
class TransactionModel {
  final int id;
  final String reference;
  final String transactionType;
  final int? senderAccountId;
  final int? receiverAccountId;
  final double amount;
  final String currency;
  final String? description;
  final String status;
  final DateTime? createdAt;

  const TransactionModel({
    required this.id,
    required this.reference,
    required this.transactionType,
    this.senderAccountId,
    this.receiverAccountId,
    required this.amount,
    required this.currency,
    this.description,
    required this.status,
    this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as int,
      reference: json['reference'] as String,
      transactionType: json['transaction_type'] as String,
      senderAccountId: json['sender_account_id'] as int?,
      receiverAccountId: json['receiver_account_id'] as int?,
      amount: double.parse(json['amount'].toString()),
      currency: json['currency'] as String,
      description: json['description'] as String?,
      status: json['status'] as String,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
    );
  }

  bool get isOutgoing =>
      transactionType == 'TRANSFER' ||
      transactionType == 'PAYMENT' ||
      transactionType == 'WITHDRAWAL';

  bool get isIncoming => transactionType == 'DEPOSIT';

  String get formattedType {
    switch (transactionType) {
      case 'TRANSFER':
        return 'Transfert';
      case 'PAYMENT':
        return 'Paiement';
      case 'DEPOSIT':
        return 'Dépôt';
      case 'WITHDRAWAL':
        return 'Retrait';
      default:
        return transactionType;
    }
  }

  String get formattedStatus {
    switch (status) {
      case 'COMPLETED':
        return 'Terminé';
      case 'PENDING':
        return 'En attente';
      case 'FAILED':
        return 'Échoué';
      default:
        return status;
    }
  }
}
