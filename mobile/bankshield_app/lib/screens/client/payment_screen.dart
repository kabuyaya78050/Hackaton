
import 'package:flutter/material.dart';

import '../../core/services/transaction_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();

  final _merchantController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _pinController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePin = true;

  @override
  void dispose() {
    _merchantController.dispose();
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

  Future<void> _confirmPayment() async {
    if (!_formKey.currentState!.validate()) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmer le paiement'),
        content: Text(
          'Commerçant : ${_merchantController.text.trim()}\n'
          'Montant : ${_amountController.text} USD\n\n'
          'Confirmez-vous ce paiement simulé ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Payer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _executePayment();
    }
  }

  Future<void> _executePayment() async {
    setState(() => _isLoading = true);

    try {
      final result = await TransactionService.payment(
        merchantName: _merchantController.text.trim(),
        amount: _amountController.text.trim().replaceAll(',', '.'),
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
          title: const Text('Paiement effectué'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Votre paiement simulé a été enregistré.'),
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

      _merchantController.clear();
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paiement'),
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
                  color: Colors.blue.shade700,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      color: Colors.white,
                      size: 42,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Paiement sécurisé',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Payez vos services et achats avec BANKSHIELD AI.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              TextFormField(
                controller: _merchantController,
                decoration: _decoration(
                  'Nom du commerçant ou service',
                  Icons.store_outlined,
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Veuillez saisir le nom du commerçant.';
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
                  onPressed: _isLoading ? null : _confirmPayment,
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
                          'Confirmer le paiement',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'Cette fonctionnalité effectue uniquement des paiements simulés. '
                'Aucun argent réel ne sera transféré.',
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
