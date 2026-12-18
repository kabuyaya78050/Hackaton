
import 'package:flutter/material.dart';

import '../../core/services/transaction_service.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _formKey = GlobalKey<FormState>();

  final _accountController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _pinController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePin = true;

  @override
  void dispose() {
    _accountController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _confirmTransfer() async {
    if (!_formKey.currentState!.validate()) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmer le transfert'),
        content: Text(
          'Voulez-vous transférer '
          '${_amountController.text} USD vers le compte '
          '${_accountController.text} ?',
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
      await _executeTransfer();
    }
  }

  Future<void> _executeTransfer() async {
    setState(() => _isLoading = true);

    try {
      final result = await TransactionService.transfer(
        receiverAccountNumber: _accountController.text.trim(),
        amount: _amountController.text.trim(),
        pin: _pinController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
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
          title: const Text('Transfert effectué'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Votre transfert simulé a été effectué.'),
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
      _formKey.currentState!.reset();
      _accountController.clear();
      _amountController.clear();
      _descriptionController.clear();
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir un montant.';
    }

    final amount = double.tryParse(value.trim().replaceAll(',', '.'));

    if (amount == null || amount <= 0 || !amount.isFinite) {
      return 'Montant invalide.';
    }

    if (value.contains('.') &&
        value.split('.').last.length > 2) {
      return 'Maximum deux chiffres après la virgule.';
    }

    if (value.contains(',') &&
        value.split(',').last.length > 2) {
      return 'Maximum deux chiffres après la virgule.';
    }

    return null;
  }

  InputDecoration _decoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau transfert'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.shade700,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.account_balance,
                      color: Colors.white,
                      size: 40,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Transfert bancaire',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Transférez de manière sécurisée vers un autre compte BANKSHIELD.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              TextFormField(
                controller: _accountController,
                decoration: _decoration(
                  'Compte bénéficiaire',
                  Icons.account_circle_outlined,
                ),
                textCapitalization: TextCapitalization.characters,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le compte bénéficiaire est obligatoire.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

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
                  'Motif du transfert (facultatif)',
                  Icons.description_outlined,
                ),
                maxLines: 2,
                maxLength: 255,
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
                  if (value == null || !RegExp(r'^\d{6}$').hasMatch(value)) {
                    return 'Le PIN doit contenir exactement 6 chiffres.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _confirmTransfer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Continuer le transfert',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'Attention : cette opération est une simulation bancaire. '
                'Vérifiez les informations avant de confirmer.',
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
