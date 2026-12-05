class PaymentCard {
  final String id;
  final String holderName;
  final String cardNumber;
  final String expiryDate;
  final String? cvv;
  final String bankName;
  final DateTime createdAt;

  const PaymentCard({
    required this.id,
    required this.holderName,
    required this.cardNumber,
    required this.expiryDate,
    this.cvv,
    required this.bankName,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'holderName': holderName,
        'cardNumber': cardNumber,
        'expiryDate': expiryDate,
        'cvv': cvv,
        'bankName': bankName,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PaymentCard.fromMap(Map<dynamic, dynamic> map) => PaymentCard(
        id: map['id'] as String,
        holderName: map['holderName'] as String? ?? '',
        cardNumber: map['cardNumber'] as String? ?? '',
        expiryDate: map['expiryDate'] as String? ?? '',
        cvv: map['cvv'] as String?,
        bankName: map['bankName'] as String? ?? '',
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}
