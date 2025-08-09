import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_paystack/flutter_paystack.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

enum PaymentProvider {
  paystack,
  flutterwave,
  monnify,
  bankTransfer,
}

enum PaymentType {
  deposit,
  withdrawal,
}

class PaymentMethodInfo {
  final PaymentProvider provider;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final bool supportDeposit;
  final bool supportWithdrawal;
  final bool isInstant;

  const PaymentMethodInfo({
    required this.provider,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    this.supportDeposit = true,
    this.supportWithdrawal = false,
    this.isInstant = true,
  });
}

class PaymentService {
  static const String _paystackPublicKey = 'pk_test_your_paystack_public_key';
  static const String _paystackSecretKey = 'sk_test_your_paystack_secret_key';
  
  static bool _initialized = false;

  // Available payment methods for Nigerians
  static const List<PaymentMethodInfo> paymentMethods = [
    PaymentMethodInfo(
      provider: PaymentProvider.paystack,
      name: 'Paystack',
      description: 'Cards, Bank Transfer, USSD',
      icon: Icons.credit_card,
      color: Colors.blue,
      supportDeposit: true,
      supportWithdrawal: true,
      isInstant: true,
    ),
    PaymentMethodInfo(
      provider: PaymentProvider.flutterwave,
      name: 'Flutterwave',
      description: 'Cards, Bank Transfer, Mobile Money',
      icon: Icons.account_balance_wallet,
      color: Colors.orange,
      supportDeposit: true,
      supportWithdrawal: true,
      isInstant: true,
    ),
    PaymentMethodInfo(
      provider: PaymentProvider.monnify,
      name: 'Monnify',
      description: 'Bank Transfer, Cards',
      icon: Icons.account_balance,
      color: Colors.green,
      supportDeposit: true,
      supportWithdrawal: true,
      isInstant: true,
    ),
    PaymentMethodInfo(
      provider: PaymentProvider.bankTransfer,
      name: 'Direct Bank Transfer',
      description: 'Transfer to dedicated account',
      icon: Icons.send_to_mobile,
      color: Colors.purple,
      supportDeposit: true,
      supportWithdrawal: false,
      isInstant: false,
    ),
  ];

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Initialize Paystack
      PaystackPlugin.initialize(publicKey: _paystackPublicKey);
      
      _initialized = true;
    } catch (e) {
      debugPrint('Payment service initialization error: $e');
    }
  }

  static List<PaymentMethodInfo> getPaymentMethods({PaymentType? type}) {
    if (type == null) return paymentMethods;
    
    return paymentMethods.where((method) {
      if (type == PaymentType.deposit) return method.supportDeposit;
      if (type == PaymentType.withdrawal) return method.supportWithdrawal;
      return true;
    }).toList();
  }

  // Paystack Integration
  static Future<PaymentResult> processPaystackPayment({
    required double amount,
    required String email,
    required String reference,
    PaymentType type = PaymentType.deposit,
  }) async {
    try {
      await initialize();

      if (type == PaymentType.deposit) {
        final charge = Charge()
          ..amount = (amount * 100).toInt() // Convert to kobo
          ..reference = reference
          ..email = email
          ..currency = 'NGN';

        final response = await PaystackPlugin.checkout(
          charge,
          method: CheckoutMethod.card,
        );

        if (response.status) {
          return PaymentResult(
            success: true,
            reference: response.reference ?? reference,
            message: 'Payment successful',
            provider: PaymentProvider.paystack,
          );
        } else {
          return PaymentResult(
            success: false,
            reference: reference,
            message: response.message ?? 'Payment failed',
            provider: PaymentProvider.paystack,
          );
        }
      } else {
        // Withdrawal via Paystack Transfer API
        return await _processPaystackWithdrawal(amount, email, reference);
      }
    } catch (e) {
      return PaymentResult(
        success: false,
        reference: reference,
        message: 'Payment error: $e',
        provider: PaymentProvider.paystack,
      );
    }
  }

  static Future<PaymentResult> _processPaystackWithdrawal(
    double amount,
    String accountNumber,
    String reference,
  ) async {
    try {
      // First, create a transfer recipient
      final recipientResponse = await http.post(
        Uri.parse('https://api.paystack.co/transferrecipient'),
        headers: {
          'Authorization': 'Bearer $_paystackSecretKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'type': 'nuban',
          'name': 'Withdrawal Account',
          'account_number': accountNumber,
          'bank_code': '044', // Example: Access Bank
          'currency': 'NGN',
        }),
      );

      if (recipientResponse.statusCode == 200) {
        final recipientData = jsonDecode(recipientResponse.body);
        final recipientCode = recipientData['data']['recipient_code'];

        // Initiate transfer
        final transferResponse = await http.post(
          Uri.parse('https://api.paystack.co/transfer'),
          headers: {
            'Authorization': 'Bearer $_paystackSecretKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'source': 'balance',
            'amount': (amount * 100).toInt(),
            'recipient': recipientCode,
            'reason': 'Wallet withdrawal',
            'reference': reference,
          }),
        );

        if (transferResponse.statusCode == 200) {
          return PaymentResult(
            success: true,
            reference: reference,
            message: 'Withdrawal initiated successfully',
            provider: PaymentProvider.paystack,
          );
        }
      }

      return PaymentResult(
        success: false,
        reference: reference,
        message: 'Withdrawal failed',
        provider: PaymentProvider.paystack,
      );
    } catch (e) {
      return PaymentResult(
        success: false,
        reference: reference,
        message: 'Withdrawal error: $e',
        provider: PaymentProvider.paystack,
      );
    }
  }


  // Flutterwave Integration (Simulated)
  static Future<PaymentResult> processFlutterwavePayment({
    required double amount,
    required String email,
    required String reference,
    PaymentType type = PaymentType.deposit,
  }) async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));
      
      // Simulate 90% success rate
      final isSuccessful = Random().nextInt(10) < 9;
      
      return PaymentResult(
        success: isSuccessful,
        reference: reference,
        message: isSuccessful ? 'Payment successful via Flutterwave' : 'Payment failed',
        provider: PaymentProvider.flutterwave,
      );
    } catch (e) {
      return PaymentResult(
        success: false,
        reference: reference,
        message: 'Payment error: $e',
        provider: PaymentProvider.flutterwave,
      );
    }
  }

  // Monnify Integration (Simulated)
  static Future<PaymentResult> processMonnifyPayment({
    required double amount,
    required String email,
    required String reference,
    PaymentType type = PaymentType.deposit,
  }) async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));
      
      // Simulate 95% success rate
      final isSuccessful = Random().nextInt(10) < 9;
      
      return PaymentResult(
        success: isSuccessful,
        reference: reference,
        message: isSuccessful ? 'Payment successful via Monnify' : 'Payment failed',
        provider: PaymentProvider.monnify,
      );
    } catch (e) {
      return PaymentResult(
        success: false,
        reference: reference,
        message: 'Payment error: $e',
        provider: PaymentProvider.monnify,
      );
    }
  }

  // Bank Transfer Integration
  static PaymentResult processBankTransfer({
    required double amount,
    required String reference,
  }) {
    // Generate dedicated account details for bank transfer
    final accountNumber = '${Random().nextInt(9000000000) + 1000000000}';
    
    return PaymentResult(
      success: true,
      reference: reference,
      message: 'Transfer ₦${amount.toStringAsFixed(0)} to Account: $accountNumber (GTBank)',
      provider: PaymentProvider.bankTransfer,
      additionalData: {
        'account_number': accountNumber,
        'bank_name': 'Guaranty Trust Bank',
        'account_name': 'QuickPass Limited',
      },
    );
  }

  // Generic payment processor
  static Future<PaymentResult> processPayment({
    required PaymentProvider provider,
    required double amount,
    required String email,
    required String reference,
    PaymentType type = PaymentType.deposit,
    Map<String, dynamic>? additionalData,
  }) async {
    switch (provider) {
      case PaymentProvider.paystack:
        return await processPaystackPayment(
          amount: amount,
          email: email,
          reference: reference,
          type: type,
        );
      case PaymentProvider.flutterwave:
        return await processFlutterwavePayment(
          amount: amount,
          email: email,
          reference: reference,
          type: type,
        );
      case PaymentProvider.monnify:
        return await processMonnifyPayment(
          amount: amount,
          email: email,
          reference: reference,
          type: type,
        );
      case PaymentProvider.bankTransfer:
        return processBankTransfer(
          amount: amount,
          reference: reference,
        );
    }
  }

  static String generateReference() {
    return 'QP_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
  }
}

class PaymentResult {
  final bool success;
  final String reference;
  final String message;
  final PaymentProvider provider;
  final Map<String, dynamic>? additionalData;

  PaymentResult({
    required this.success,
    required this.reference,
    required this.message,
    required this.provider,
    this.additionalData,
  });
}