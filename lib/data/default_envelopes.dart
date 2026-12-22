import 'package:sakuquest/domain/models/envelope.dart';

/// Envelopes that exist from the first start of the app.
const defaultEnvelopes = [
  Envelope(name: 'Dana Insiden', kind: EnvelopeKind.incidentFund, sortOrder: 0),
  Envelope(name: 'Dana PHK', kind: EnvelopeKind.incomeLossFund, sortOrder: 1),
];
