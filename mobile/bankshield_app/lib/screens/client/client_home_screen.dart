import 'package:flutter/material.dart';

import '../../core/services/account_service.dart';
import '../../core/services/transaction_service.dart';
import '../../models/account_model.dart';
import '../../models/transaction_model.dart';

import 'transactions_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'transfer_screen.dart';
import 'payment_screen.dart';
import 'cash_operation_screen.dart';

class ClientHomeScreen extends StatefulWidget {
  final Map<String, dynamic> profile;

  const ClientHomeScreen({super.key, required this.profile});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  static const navy = Color(0xFF101D38);
  static const green = Color(0xFF087F68);
  static const background = Color(0xFFF5F7FA);

  AccountModel? account;
  List<TransactionModel> transactions = [];

  bool isLoading = true;
  bool showBalance = true;
  String? errorMessage;

  String get clientName {
    final name = widget.profile['full_name']?.toString() ?? 'Client';
    return name.split(' ').first;
  }

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        AccountService.getAccountSummary(),
        TransactionService.getHistory(),
      ]);

      if (!mounted) return;

      final accountData = Map<String, dynamic>.from(results[0] as Map);

      final history = results[1] as List;

      final transactionList = history.map((item) {
        return TransactionModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();

      setState(() {
        account = AccountModel.fromJson(accountData);
        transactions = transactionList;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  String money(double amount) {
    return '${amount.toStringAsFixed(2)} ${account?.currency ?? 'USD'}';
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Date inconnue';

    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day/$month/${local.year} à $hour:$minute';
  }

  Future<void> openScreen(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

    if (mounted) {
      await loadDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.shield_outlined),
            SizedBox(width: 10),
            Text(
              'BANKSHIELD AI',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: loadDashboard,
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? _buildError()
          : account == null
          ? _buildError()
          : RefreshIndicator(
              onRefresh: loadDashboard,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 800;

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: wide ? 35 : 18,
                      vertical: 22,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1250),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildWelcome(),
                            const SizedBox(height: 25),
                            _buildBalanceCard(),
                            const SizedBox(height: 25),
                            _buildQuickActions(),
                            const SizedBox(height: 25),
                            if (wide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 3, child: _buildLimitCard()),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    flex: 2,
                                    child: _buildSecurityCard(),
                                  ),
                                ],
                              )
                            else ...[
                              _buildLimitCard(),
                              const SizedBox(height: 18),
                              _buildSecurityCard(),
                            ],
                            const SizedBox(height: 28),
                            _buildTransactions(),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE3F2EE),
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              break;
            case 1:
              openScreen(const TransactionsScreen());
              break;
            case 2:
              openScreen(const NotificationsScreen());
              break;
            case 3:
              openScreen(const ProfileScreen());
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz),
            label: 'Transactions',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            label: 'Alertes',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 55,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 15),
            const Text(
              'Impossible de charger le tableau de bord',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              errorMessage ?? 'Les informations du compte sont indisponibles.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: loadDashboard,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bonjour, $clientName !',
                style: const TextStyle(
                  color: navy,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Bienvenue dans votre espace bancaire.',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2EE),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.verified_user_outlined,
            color: green,
            size: 27,
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard() {
    final currentAccount = account!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navy, Color(0xFF1C365A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.15),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'SOLDE DISPONIBLE',
                style: TextStyle(
                  color: Colors.white70,
                  letterSpacing: 1.2,
                  fontSize: 12,
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() => showBalance = !showBalance);
                },
                icon: Icon(
                  showBalance
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            showBalance ? money(currentAccount.balance) : '••••••••',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'NUMÉRO DE COMPTE',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 11,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          SelectableText(
            currentAccount.accountNumber,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 22),
          const Divider(color: Colors.white24),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white70,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Compte bancaire • ${currentAccount.currency}',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Opérations rapides',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final count = constraints.maxWidth >= 600 ? 4 : 2;

            return GridView.count(
              crossAxisCount: count,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.2,
              children: [
                _actionButton(
                  Icons.send_outlined,
                  'Transférer',
                  () => openScreen(const TransferScreen()),
                ),
                _actionButton(
                  Icons.receipt_long_outlined,
                  'Payer',
                  () => openScreen(const PaymentScreen()),
                ),
                _actionButton(
                  Icons.add_card_outlined,
                  'Dépôt / Retrait',
                  () => openScreen(const CashOperationScreen()),
                ),
                _actionButton(
                  Icons.history,
                  'Historique',
                  () => openScreen(const TransactionsScreen()),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _actionButton(IconData icon, String label, VoidCallback onPressed) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE5E9EF)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: green, size: 22),
              const SizedBox(width: 9),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLimitCard() {
    final currentAccount = account!;

    final percentage = currentAccount.dailyLimit <= 0
        ? 0.0
        : (currentAccount.dailyUsed / currentAccount.dailyLimit).clamp(
            0.0,
            1.0,
          );

    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.speed, color: green),
              SizedBox(width: 10),
              Text(
                'Mes limites quotidiennes',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _limitLine('Plafond quotidien', money(currentAccount.dailyLimit)),
          const SizedBox(height: 13),
          _limitLine('Montant utilisé', money(currentAccount.dailyUsed)),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 12,
              backgroundColor: const Color(0xFFE7ECEF),
              valueColor: const AlwaysStoppedAnimation<Color>(green),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(percentage * 100).toStringAsFixed(0)} % utilisé',
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
              Flexible(
                child: Text(
                  '${money(currentAccount.dailyRemaining)} restants',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: green,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _limitLine(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.black54)),
        Text(
          value,
          style: const TextStyle(color: navy, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSecurityCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.security, color: green),
              SizedBox(width: 10),
              Text(
                'Sécurité du compte',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F5EF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_user, color: green, size: 25),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Espace sécurisé',
                        style: TextStyle(
                          color: green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Consultez régulièrement vos alertes.',
                        style: TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          InkWell(
            onTap: () => openScreen(const NotificationsScreen()),
            child: const Row(
              children: [
                Icon(Icons.notifications_active_outlined, color: navy),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Consulter les alertes de sécurité',
                    style: TextStyle(color: Colors.black87),
                  ),
                ),
                Icon(Icons.chevron_right, color: green),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactions() {
    final recentTransactions = transactions.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Transactions récentes',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            TextButton(
              onPressed: () => openScreen(const TransactionsScreen()),
              child: const Text('Tout voir', style: TextStyle(color: green)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (recentTransactions.isEmpty)
          _sectionCard(
            child: const Center(
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 38,
                    color: Colors.black38,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Aucune transaction pour le moment.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
          )
        else
          ...recentTransactions.map(_buildTransactionItem),
      ],
    );
  }

  Widget _buildTransactionItem(TransactionModel transaction) {
    final isIncoming = transaction.isIncoming;
    final color = isIncoming ? green : Colors.redAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8ECF0)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.10),
          child: Icon(
            isIncoming ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
          ),
        ),
        title: Text(
          transaction.formattedType,
          style: const TextStyle(fontWeight: FontWeight.w600, color: navy),
        ),
        subtitle: Text(
          formatDate(transaction.createdAt),
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Text(
          '${isIncoming ? '+' : '-'} ${money(transaction.amount)}',
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE8ECF0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}
