class PasswordCategory {
  static const String social = 'social';
  static const String banking = 'banking';
  static const String work = 'work';
  static const String email = 'email';
  static const String shopping = 'shopping';
  static const String other = 'other';

  static const List<String> all = [
    social,
    banking,
    work,
    email,
    shopping,
    other,
  ];
}

class PasswordEntry {
  final String id;
  final String title;
  final String username;
  final String password;
  final String websiteUrl;
  final String category;
  final String notes;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PasswordEntry({
    required this.id,
    required this.title,
    required this.username,
    required this.password,
    this.websiteUrl = '',
    this.category = PasswordCategory.other,
    this.notes = '',
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
  });

  PasswordEntry copyWith({
    String? id,
    String? title,
    String? username,
    String? password,
    String? websiteUrl,
    String? category,
    String? notes,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PasswordEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      username: username ?? this.username,
      password: password ?? this.password,
      websiteUrl: websiteUrl ?? this.websiteUrl,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'username': username,
      'password': password,
      'websiteUrl': websiteUrl,
      'category': category,
      'notes': notes,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory PasswordEntry.fromMap(Map<dynamic, dynamic> map) {
    final now = DateTime.now();
    return PasswordEntry(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      username: (map['username'] ?? '').toString(),
      password: (map['password'] ?? '').toString(),
      websiteUrl: (map['websiteUrl'] ?? '').toString(),
      category: (map['category'] ?? PasswordCategory.other).toString(),
      notes: (map['notes'] ?? '').toString(),
      isFavorite: map['isFavorite'] == true,
      createdAt: DateTime.tryParse((map['createdAt'] ?? '').toString()) ?? now,
      updatedAt: DateTime.tryParse((map['updatedAt'] ?? '').toString()) ?? now,
    );
  }
}
