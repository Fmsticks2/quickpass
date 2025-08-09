import 'package:flutter/material.dart';
import 'package:quickpass/services/storage_service.dart';
import 'package:quickpass/services/payment_service.dart';
import 'package:quickpass/models/user.dart';
import 'package:quickpass/models/wallet_transaction.dart';
import 'package:quickpass/widgets/custom_button.dart';

class MerchantWithdrawalScreen extends StatefulWidget {
  const MerchantWithdrawalScreen({super.key});

  @override
  State<MerchantWithdrawalScreen> createState() => _MerchantWithdrawalScreenState();
}

class _MerchantWithdrawalScreenState extends State<MerchantWithdrawalScreen> with TickerProviderStateMixin {
  User? _currentUser;
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  
  PaymentMethodInfo? _selectedMethod;
  String? _selectedBank;
  bool _isLoading = false;
  bool _accountVerified = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<Map<String, String>> _nigerianBanks = [
    {'name': 'Access Bank', 'code': '044'},
    {'name': 'Guaranty Trust Bank', 'code': '058'},
    {'name': 'Zenith Bank', 'code': '057'},
    {'name': 'First Bank of Nigeria', 'code': '011'},
    {'name': 'United Bank for Africa', 'code': '033'},
    {'name': 'Fidelity Bank', 'code': '070'},
    {'name': 'Union Bank of Nigeria', 'code': '032'},
    {'name': 'Sterling Bank', 'code': '232'},
    {'name': 'Stanbic IBTC Bank', 'code': '221'},
    {'name': 'Ecobank Nigeria', 'code': '050'},
    {'name': 'Citibank Nigeria', 'code': '023'},
    {'name': 'Wema Bank', 'code': '035'},
    {'name': 'FCMB', 'code': '214'},
    {'name': 'Keystone Bank', 'code': '082'},
    {'name': 'Polaris Bank', 'code': '076'},
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _loadUser();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _amountController.dispose();
    _accountNumberController.dispose();
    _accountNameController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await StorageService.getUser();
    setState(() => _currentUser = user);
  }

  String? _validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter amount';
    }
    if (double.tryParse(value) == null) {
      return 'Please enter a valid amount';
    }
    final amount = double.parse(value);
    if (amount < 1000) {
      return 'Minimum withdrawal is ₦1,000';
    }
    final userBalance = _currentUser?.balance ?? 0.0;
    if (amount > userBalance) {
      return 'Insufficient balance';
    }
    return null;
  }

  String? _validateAccountNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter account number';
    }
    if (value.length != 10) {
      return 'Account number must be 10 digits';
    }
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Account number must contain only digits';
    }
    return null;
  }

  String? _validateAccountName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter account name';
    }
    if (value.length < 2) {
      return 'Account name too short';
    }
    return null;
  }

  Future<void> _verifyAccount() async {
    if (!_formKey.currentState!.validate() || _selectedBank == null) return;

    setState(() => _isLoading = true);

    try {
      // Simulate account verification
      await Future.delayed(const Duration(seconds: 2));
      
      // Simulate verification result (85% success rate)
      final isVerified = DateTime.now().millisecond % 100 < 85;
      
      if (isVerified) {
        setState(() => _accountVerified = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account verified successfully! ✅'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account verification failed. Please check details.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Verification error: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _processWithdrawal() async {
    if (!_formKey.currentState!.validate() || 
        _selectedMethod == null || 
        !_accountVerified) return;

    setState(() => _isLoading = true);

    try {
      final amount = double.parse(_amountController.text);
      final reference = PaymentService.generateReference();

      final result = await PaymentService.processPayment(
        provider: _selectedMethod!.provider,
        amount: amount,
        email: _currentUser!.email,
        reference: reference,
        type: PaymentType.withdrawal,
        additionalData: {
          'account_number': _accountNumberController.text,
          'bank_code': _nigerianBanks.firstWhere((bank) => bank['name'] == _selectedBank)['code'],
          'account_name': _accountNameController.text,
        },
      );

      if (result.success) {
        // Deduct from user balance
        final newBalance = (_currentUser?.balance ?? 0.0) - amount;
        await StorageService.updateUserBalance(newBalance);
        
        // Add withdrawal transaction
        final transaction = WalletTransaction(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          amount: amount,
          date: DateTime.now(),
          type: WalletTransactionType.withdrawal,
          description: 'Withdrawal to ${_selectedBank}',
          reference: reference,
        );
        
        await StorageService.addWalletTransaction(transaction);
        
        Navigator.of(context).pop();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('₦${amount.toStringAsFixed(0)} withdrawal initiated! 🎉'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Withdrawal error: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final withdrawalMethods = PaymentService.getPaymentMethods(type: PaymentType.withdrawal);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Withdraw Funds',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        backgroundColor: colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Balance Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colorScheme.secondary,
                        colorScheme.secondary.withValues(alpha: 0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.secondary.withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.account_balance_wallet,
                        size: 36,
                        color: colorScheme.onSecondary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Available Balance',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onSecondary.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '₦${(_currentUser?.balance ?? 0.0).toStringAsFixed(0)}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Withdrawal Amount
                Text(
                  'Withdrawal Amount',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: _validateAmount,
                  onChanged: (_) => setState(() => _accountVerified = false),
                  decoration: InputDecoration(
                    labelText: 'Amount (₦)',
                    hintText: 'Enter withdrawal amount',
                    prefixIcon: Icon(Icons.currency_exchange, color: colorScheme.primary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: colorScheme.surface,
                  ),
                ),
                const SizedBox(height: 24),

                // Payment Method Selection
                Text(
                  'Select Withdrawal Method',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),

                ...withdrawalMethods.map((method) {
                  final isSelected = _selectedMethod == method;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => setState(() {
                        _selectedMethod = method;
                        _accountVerified = false;
                      }),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected ? method.color.withValues(alpha: 0.1) : colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? method.color : colorScheme.outline.withValues(alpha: 0.3),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: method.color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(method.icon, color: method.color, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    method.name,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                  Text(
                                    method.description,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (method.isInstant)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Instant',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            if (isSelected)
                              Icon(Icons.check_circle, color: method.color),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 24),

                if (_selectedMethod != null) ...[
                  // Bank Selection
                  Text(
                    'Select Bank',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  DropdownButtonFormField<String>(
                    value: _selectedBank,
                    onChanged: (value) => setState(() {
                      _selectedBank = value;
                      _accountVerified = false;
                    }),
                    validator: (value) => value == null ? 'Please select a bank' : null,
                    decoration: InputDecoration(
                      labelText: 'Choose Bank',
                      prefixIcon: Icon(Icons.account_balance, color: colorScheme.primary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: colorScheme.surface,
                    ),
                    items: _nigerianBanks.map((bank) {
                      return DropdownMenuItem<String>(
                        value: bank['name'],
                        child: Text(bank['name']!),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Account Number
                  TextFormField(
                    controller: _accountNumberController,
                    keyboardType: TextInputType.number,
                    validator: _validateAccountNumber,
                    onChanged: (_) => setState(() => _accountVerified = false),
                    decoration: InputDecoration(
                      labelText: 'Account Number',
                      hintText: 'Enter 10-digit account number',
                      prefixIcon: Icon(Icons.numbers, color: colorScheme.primary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: colorScheme.surface,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Account Name
                  TextFormField(
                    controller: _accountNameController,
                    textCapitalization: TextCapitalization.words,
                    validator: _validateAccountName,
                    onChanged: (_) => setState(() => _accountVerified = false),
                    decoration: InputDecoration(
                      labelText: 'Account Name',
                      hintText: 'Enter account holder name',
                      prefixIcon: Icon(Icons.person, color: colorScheme.primary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: colorScheme.surface,
                      suffixIcon: _accountVerified 
                        ? const Icon(Icons.verified, color: Colors.green)
                        : null,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Verify Account Button
                  if (!_accountVerified)
                    CustomButton(
                      text: 'Verify Account Details',
                      onPressed: _verifyAccount,
                      isLoading: _isLoading,
                      icon: Icons.verified_user,
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Account Verified',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green,
                                  ),
                                ),
                                Text(
                                  '${_accountNameController.text} • ${_selectedBank}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.green.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Process Withdrawal Button
                  CustomButton(
                    text: 'Process Withdrawal',
                    onPressed: _accountVerified ? _processWithdrawal : null,
                    isLoading: _isLoading,
                    icon: Icons.send,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}