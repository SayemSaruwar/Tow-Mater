enum FailureKind { network, validation, notFound, unknown }

class Failure implements Exception {
  const Failure(this.kind, this.message);

  const Failure.network([this.message = 'Network error.'])
      : kind = FailureKind.network;

  const Failure.validation([this.message = 'Invalid input.'])
      : kind = FailureKind.validation;

  const Failure.notFound([this.message = 'Resource not found.'])
      : kind = FailureKind.notFound;

  const Failure.unknown([this.message = 'An unexpected error occurred.'])
      : kind = FailureKind.unknown;

  final FailureKind kind;
  final String message;

  @override
  String toString() => 'Failure(${kind.name}): $message';
}
