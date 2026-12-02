/// Result of [ValidateTransfer].
class TransferCheck {
  const TransferCheck({required this.accepted, required this.available});

  final bool accepted;

  /// Balance of the source envelope, shown to the user when rejected.
  final int available;
}

/// A transfer larger than the source envelope balance is rejected (US-06).
class ValidateTransfer {
  const ValidateTransfer();

  TransferCheck call({required int fromBalance, required int amount}) {
    return TransferCheck(accepted: amount <= fromBalance, available: fromBalance);
  }
}
