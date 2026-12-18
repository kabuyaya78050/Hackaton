
class AccountModel {
  final String accountNumber;
  final double balance;
  final String currency;
  final double dailyLimit;
  final double dailyUsed;
  final double dailyRemaining;

  const AccountModel({
    required this.accountNumber,
    required this.balance,
    required this.currency,
    required this.dailyLimit,
    required this.dailyUsed,
    required this.dailyRemaining,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      accountNumber: json['account_number'].toString(),
      balance: double.parse(json['balance'].toString()),
      currency: json['currency'].toString(),
      dailyLimit: double.parse(json['daily_limit'].toString()),
      dailyUsed: double.parse(json['daily_used'].toString()),
      dailyRemaining: double.parse(json['daily_remaining'].toString()),
    );
  }
}
