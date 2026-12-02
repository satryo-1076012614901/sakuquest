import 'package:sakuquest/domain/models/envelope.dart';

/// Read model: an envelope together with its derived balance.
class EnvelopeWithBalance {
  const EnvelopeWithBalance({required this.envelope, required this.balance});

  final Envelope envelope;
  final int balance;
}
