import "package:equatable/equatable.dart";

enum PairingStatus{ valid, invalid}

class PairingCode extends Equatable{
<<<<<<< HEAD
=======
  final String userId;
>>>>>>> c55a0da8d71f6c36ca796a952197390b4f7d3cbe
  final int turbineId;
  final String codeHash;
  final PairingStatus status;
  final DateTime? expiresAt;
  final DateTime? createdAt;
  final DateTime? validatedAt;

  const PairingCode({
<<<<<<< HEAD
=======
    this.userId = "",
>>>>>>> c55a0da8d71f6c36ca796a952197390b4f7d3cbe
    this.turbineId = 0,
    this.codeHash = "",
    this.status = PairingStatus.invalid,
    this.expiresAt,
    this.createdAt,
    this.validatedAt
  });

  @override
<<<<<<< HEAD
  List<Object?> get props => [turbineId, codeHash, createdAt];
=======
  List<Object?> get props => [userId, turbineId, codeHash, createdAt];
>>>>>>> c55a0da8d71f6c36ca796a952197390b4f7d3cbe
}