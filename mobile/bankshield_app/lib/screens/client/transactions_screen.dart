
import 'package:flutter/material.dart';

import '../../core/services/transaction_service.dart';
import '../../models/transaction_model.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<TransactionModel> transactions = [];

  bool isLoading = true;
  String? errorMessage;
  String selectedFilter = 'TOUS';

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await TransactionService.getHistory();

      final result = data
          .map((json) => TransactionModel.fromJson(json))
          .toList();

      if (!mounted) return;

      setState(() {
        transactions = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  List<TransactionModel> get filteredTransactions {
    switch (selectedFilter) {
      case 'ENTRÉES':
        return transactions.where((t) => t.isIncoming).toList();

      case 'SORTIES':
        return transactions.where((t) => t.isOutgoing).toList();

      default:
        return transactions;
    }
  }

  Color typeColor(String type) {
    switch (type) {
      case 'DEPOSIT':
        return Colors.green;
      case 'WITHDRAWAL':
        return Colors.orange;
      case 'PAYMENT':
        return Colors.blue;
      default:
        return Colors.purple;
    }
  }

  IconData typeIcon(String type) {
    switch (type) {
      case 'DEPOSIT':
        return Icons.south_west;
      case 'WITHDRAWAL':
        return Icons.north_east;
      case 'PAYMENT':
        return Icons.shopping_bag_outlined;
      default:
        return Icons.swap_horiz;
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Date inconnue';

    final local = date.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year}  '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final items = filteredTransactions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des transactions'),
        actions: [
          IconButton(
            onPressed: isLoading ? null : loadTransactions,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                filterButton('TOUS'),
                const SizedBox(width: 8),
                filterButton('ENTRÉES'),
                const SizedBox(width: 8),
                filterButton('SORTIES'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 45,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                errorMessage!,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: loadTransactions,
                                child: const Text('Réessayer'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : items.isEmpty
                        ? const Center(
                            child: Text(
                              'Aucune transaction trouvée.',
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: loadTransactions,
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: items.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                return transactionCard(items[index]);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget filterButton(String filter) {
    final selected = selectedFilter == filter;

    return Expanded(
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            selectedFilter = filter;
          });
        },
        style: OutlinedButton.styleFrom(
          backgroundColor:
              selected ? Colors.blue.shade700 : Colors.transparent,
          foregroundColor:
              selected ? Colors.white : Colors.blue.shade700,
        ),
        child: Text(filter),
      ),
    );
  }

  Widget transactionCard(TransactionModel transaction) {
    final color = typeColor(transaction.transactionType);
    final outgoing = transaction.isOutgoing;

    return Card(
      elevation: 1,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withAlpha(25),
          child: Icon(
            typeIcon(transaction.transactionType),
            color: color,
          ),
        ),
        title: Text(
          transaction.formattedType,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(formatDate(transaction.createdAt)),
            Text(
              transaction.reference,
              style: const TextStyle(fontSize: 11),
            ),
            if (transaction.description != null &&
                transaction.description!.isNotEmpty)
              Text(transaction.description!),
            Text(
              transaction.formattedStatus,
              style: TextStyle(
                color: transaction.status == 'COMPLETED'
                    ? Colors.green
                    : Colors.orange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: Text(
          '${outgoing ? '-' : '+'}'
          '${transaction.amount.toStringAsFixed(2)} '
          '${transaction.currency}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: outgoing ? Colors.red : Colors.green,
          ),
        ),
      ),
    );
  }
}
