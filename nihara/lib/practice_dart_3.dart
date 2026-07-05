// 📚 Day 3 Practice: Advanced Dart 3.0 Features (Sealed Classes & Pattern Matching)
// Target: Senior-level State Representation (e.g., Card Company API Transactions)


// ── 1. The Sealed Class (Core pattern for robust State Management) ────
// 'sealed' prevents outside libraries from extending this class. 
// The compiler guarantees that our switch expressions are exhaustive (we must handle all cases).
sealed class CardTransactionState {}

class TransactionPending extends CardTransactionState {}

class TransactionSuccess extends CardTransactionState {
  final String referenceId;
  final double amount;
  final String merchantName;

  TransactionSuccess({
    required this.referenceId,
    required this.amount,
    required this.merchantName,
  });
}

class TransactionFailed extends CardTransactionState {
  final String errorCode;
  final String errorMessage;

  TransactionFailed({
    required this.errorCode,
    required this.errorMessage,
  });
}

// ── 2. The Switch Expression & Records (Dart 3.0) ────────────────────
// Using pattern matching to unpack properties directly inside a switch.
String handleTransactionState(CardTransactionState state) {
  return switch (state) {
    TransactionPending() => '⏳ Processing your card transaction... Please wait.',
    
    // Pattern matching unpacks 'amount' and 'merchantName' directly!
    TransactionSuccess(:final amount, :final merchantName, :final referenceId) =>
      '✅ Success! Charged ₹$amount at $merchantName. Ref: $referenceId',
      
    TransactionFailed(:final errorCode, :final errorMessage) =>
      '❌ Transaction Failed ($errorCode): $errorMessage',
  };
}

// ── 3. Dart 3.0 Records (Returning Multiple Values cleanly) ──────────
// No more creating custom wrapper classes just to return two values from a function.
(double usd, double eur) convertCurrency(double inrAmount) {
  const double usdRate = 0.012; // ₹1 INR = $0.012 USD
  const double eurRate = 0.011; // ₹1 INR = €0.011 EUR
  
  return (inrAmount * usdRate, inrAmount * eurRate);
}

void main() {
  print('=== 💳 The Card Company: Dart 3.0 Features Test ===\n');

  // Let's create an list of random transaction states
  final List<CardTransactionState> transactions = [
    TransactionPending(),
    TransactionSuccess(
      referenceId: 'TXN-987213',
      amount: 1499.50,
      merchantName: 'ZARA - Gurgaon Mall',
    ),
    TransactionFailed(
      errorCode: 'INSUFFICIENT_FUNDS',
      errorMessage: 'Your card credit limit has been exceeded.',
    ),
  ];

  // 1. Evaluate States using Pattern Matching
  print('--- Processing Transaction Ledger ---');
  for (final state in transactions) {
    final statusMessage = handleTransactionState(state);
    print(statusMessage);
  }
  print('');

  // 2. Test Records & Destructuring
  print('--- Testing Multi-Currency Conversions ---');
  final amountInr = 5000.0;
  
  // Destructure the Record directly into separate variables!
  final (amountUsd, amountEur) = convertCurrency(amountInr);
  
  print('Original: ₹$amountInr INR');
  print('Converted USD: \$${amountUsd.toStringAsFixed(2)}');
  print('Converted EUR: €${amountEur.toStringAsFixed(2)}\n');
  
  print('==================================================');
}
