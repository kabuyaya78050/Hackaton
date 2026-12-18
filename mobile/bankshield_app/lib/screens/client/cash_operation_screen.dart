
import 'package:flutter/material.dart';

import '../../core/services/transaction_service.dart';

enum CashOperationType { deposit, withdrawal }

class CashOperationScreen extends StatefulWidget {
  const CashOperationScreen({super.key});

  @override
  State<CashOperationScreen> createState() =>
      _CashOperationScreenState();
}

class _CashOperationScreenState extends State<CashOperationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _pinController = TextEditingController();

  CashOperationType _operationType = CashOperationType.deposit;

  bool _isLoading = false;
  bool _obscurePin = true;

  bool get _isDeposit =>
      _operationType == CashOperationType.deposit;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir un montant.';
    }

    final normalized = value.trim().replaceAll(',', '.');
    final amount = double.tryParse(normalized);

    if (amount == null || !amount.isFinite || amount <= 0) {
      return 'Montant invalide.';
    }

    if (normalized.contains('.') &&
        normalized.split('.').last.length > 2) {
      return 'Maximum deux chiffres après la virgule.';
    }

    return null;
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  Future<void> _confirmOperation() async {
    if (!_formKey.currentState!.validate()) return;

    final operation = _isDeposit ? 'déposer' : 'retirer';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Confirmer le ${_isDeposit ? 'dépôt' : 'retrait'}'),
        content: Text(
          'Voulez-vous $operation '
          '${_amountController.text} USD ?\n\n'
          'Cette opération est une simulation.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _executeOperation();
    }
  }

  Future<void> _executeOperation() async {
    setState(() => _isLoading = true);

    try {
      final amount =
          _amountController.text.trim().replaceAll(',', '.');

      final description =
          _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim();

      final result = _isDeposit
          ? await TransactionService.deposit(
              amount: amount,
              pin: _pinController.text.trim(),
              description: description,
            )
          : await TransactionService.withdrawal(
              amount: amount,
              pin: _pinController.text.trim(),
              description: description,
            );

      if (!mounted) return;

      setState(() => _isLoading = false);
      _pinController.clear();

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 55,
          ),
          title: Text(
            '${_isDeposit ? 'Dépôt' : 'Retrait'} effectué',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Opération simulée enregistrée.'),
              const SizedBox(height: 12),
              Text('Référence : ${result['reference']}'),
              Text('Montant : ${result['amount']} ${result['currency']}'),
              Text('Statut : ${result['status']}'),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Terminer'),
            ),
          ],
        ),
      );

      if (!mounted) return;

      _amountController.clear();
      _descriptionController.clear();
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final operationColor =
        _isDeposit ? Colors.green : Colors.orange;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dépôt et retrait'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: operationColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Icon(
                      _isDeposit
                          ? Icons.south_west
                          : Icons.north_east,
                      color: Colors.white,
                      size: 42,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isDeposit ? 'Dépôt' : 'Retrait',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Gérez vos opérations de caisse simulées.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Type d’opération',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              SegmentedButton<CashOperationType>(
                segments: const [
                  ButtonSegment(
                    value: CashOperationType.deposit,
                    label: Text('Dépôt'),
                    icon: Icon(Icons.south_west),
                  ),
                  ButtonSegment(
                    value: CashOperationType.withdrawal,
                    label: Text('Retrait'),
                    icon: Icon(Icons.north_east),
                  ),
                ],
                selected: {_operationType},
                onSelectionChanged: _isLoading
                    ? null
                    : (selection) {
                        setState(() {
                          _operationType = selection.first;
                        });
                      },
              ),

              const SizedBox(height: 22),

              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _decoration(
                  'Montant (USD)',
                  Icons.attach_money,
                ),
                validator: _validateAmount,
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _descriptionController,
                decoration: _decoration(
                  'Description (facultative)',
                  Icons.description_outlined,
                ),
                maxLength: 255,
                maxLines: 2,
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _pinController,
                keyboardType: TextInputType.number,
                obscureText: _obscurePin,
                maxLength: 6,
                decoration: _decoration(
                  'PIN de sécurité',
                  Icons.lock_outline,
                ).copyWith(
                  counterText: '',
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePin = !_obscurePin;
                      });
                    },
                    icon: Icon(
                      _obscurePin
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null ||
                      !RegExp(r'^\d{6}$').hasMatch(value)) {
                    return 'Le PIN doit contenir exactement 6 chiffres.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _confirmOperation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: operationColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : Text(
                          'Confirmer le ${_isDeposit ? 'dépôt' : 'retrait'}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'BANKSHIELD AI : cette fonctionnalité est réservée '
                'à la simulation. Aucun argent réel n’est déplacé.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
