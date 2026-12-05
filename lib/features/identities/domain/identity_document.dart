class IdentityDocument {
  final String id;
  final String fullName;
  final String documentNumber;
  final String documentType;
  final String countryName;
  final String? expiryDate;
  final DateTime createdAt;

  const IdentityDocument({
    required this.id,
    required this.fullName,
    required this.documentNumber,
    required this.documentType,
    required this.countryName,
    this.expiryDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'fullName': fullName,
        'documentNumber': documentNumber,
        'documentType': documentType,
        'countryName': countryName,
        'expiryDate': expiryDate,
        'createdAt': createdAt.toIso8601String(),
      };

  factory IdentityDocument.fromMap(Map<dynamic, dynamic> map) => IdentityDocument(
        id: map['id'] as String,
        fullName: map['fullName'] as String? ?? '',
        documentNumber: map['documentNumber'] as String? ?? '',
        documentType: map['documentType'] as String? ?? 'National ID',
        countryName: map['countryName'] as String? ?? 'Egypt',
        expiryDate: map['expiryDate'] as String?,
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}
