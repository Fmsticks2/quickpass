import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quickpass/models/transaction.dart';
import 'package:quickpass/models/user.dart';
import 'package:quickpass/models/wallet_transaction.dart';

class StorageService {
  static const String _transactionsKey = 'transactions';
  static const String _userLoggedInKey = 'user_logged_in';
  static const String _userDataKey = 'user_data';
  static const String _walletTransactionsKey = 'wallet_transactions';
  static const String _userNameKey = 'user_name';
  static const String _onboardingCompletedKey = 'onboarding_completed';

  static Future<List<Transaction>> getTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = prefs.getStringList(_transactionsKey);
    
    if (transactionsJson == null || transactionsJson.isEmpty) {
      // Return sample transactions if none exist
      final sampleTransactions = Transaction.getSampleTransactions();
      await saveTransactions(sampleTransactions);
      return sampleTransactions;
    }
    
    return transactionsJson
        .map((json) => Transaction.fromJson(jsonDecode(json)))
        .toList();
  }

  static Future<void> saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = transactions
        .map((transaction) => jsonEncode(transaction.toJson()))
        .toList();
    await prefs.setStringList(_transactionsKey, transactionsJson);
  }

  static Future<void> addTransaction(Transaction transaction) async {
    final transactions = await getTransactions();
    transactions.insert(0, transaction); // Add to beginning
    await saveTransactions(transactions);
  }

  static Future<bool> isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_userLoggedInKey) ?? false;
  }

  static Future<void> setUserLoggedIn(bool loggedIn, {String? userName}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_userLoggedInKey, loggedIn);
    if (userName != null) {
      await prefs.setString(_userNameKey, userName);
    }
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_userLoggedInKey, false);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userDataKey);
  }

  // User data methods
  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, jsonEncode(user.toJson()));
  }

  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userDataKey);
    if (userData != null) {
      return User.fromJson(jsonDecode(userData));
    }
    return null;
  }

  static Future<void> updateUserBalance(double newBalance) async {
    final user = await getUser();
    if (user != null) {
      final updatedUser = user.copyWith(balance: newBalance);
      await saveUser(updatedUser);
    }
  }

  // Wallet transaction methods
  static Future<List<WalletTransaction>> getWalletTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = prefs.getStringList(_walletTransactionsKey);
    
    if (transactionsJson == null || transactionsJson.isEmpty) {
      return [];
    }
    
    return transactionsJson
        .map((json) => WalletTransaction.fromJson(jsonDecode(json)))
        .toList();
  }

  static Future<void> addWalletTransaction(WalletTransaction transaction) async {
    final transactions = await getWalletTransactions();
    transactions.insert(0, transaction);
    
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = transactions
        .map((transaction) => jsonEncode(transaction.toJson()))
        .toList();
    await prefs.setStringList(_walletTransactionsKey, transactionsJson);
  }

  // Onboarding methods
  static Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingCompletedKey) ?? false;
  }

  static Future<void> setOnboardingCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingCompletedKey, completed);
  }
}