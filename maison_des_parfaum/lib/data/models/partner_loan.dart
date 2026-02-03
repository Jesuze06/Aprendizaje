/// Modelo para registrar préstamos/retiros del negocio por los socios
class PartnerLoan {
  final String id;
  final String partnerName; // "Tú" o nombre del socio
  final double amount;
  final String? description;
  final DateTime loanDate;
  final bool isReturned; // Si ya se devolvió
  final DateTime? returnDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  PartnerLoan({
    required this.id,
    required this.partnerName,
    required this.amount,
    this.description,
    required this.loanDate,
    this.isReturned = false,
    this.returnDate,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Calcula el estado del préstamo
  String getStatus() {
    if (isReturned) {
      return 'Devuelto';
    }
    final daysSince = DateTime.now().difference(loanDate).inDays;
    if (daysSince > 30) return 'Antiguo (${daysSince} días)';
    if (daysSince > 7) return 'Pendiente (${daysSince} días)';
    return 'Reciente';
  }

  /// Compara con otro préstamo
  PartnerLoan copyWith({
    String? id,
    String? partnerName,
    double? amount,
    String? description,
    DateTime? loanDate,
    bool? isReturned,
    DateTime? returnDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PartnerLoan(
      id: id ?? this.id,
      partnerName: partnerName ?? this.partnerName,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      loanDate: loanDate ?? this.loanDate,
      isReturned: isReturned ?? this.isReturned,
      returnDate: returnDate ?? this.returnDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convierte a JSON para guardar en BD
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'partnerName': partnerName,
      'amount': amount,
      'description': description,
      'loanDate': loanDate.toIso8601String(),
      'isReturned': isReturned ? 1 : 0,
      'returnDate': returnDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Crea desde JSON
  factory PartnerLoan.fromJson(Map<String, dynamic> json) {
    return PartnerLoan(
      id: json['id'] as String,
      partnerName: json['partnerName'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String?,
      loanDate: DateTime.parse(json['loanDate'] as String),
      isReturned: (json['isReturned'] as int) == 1,
      returnDate: json['returnDate'] != null
          ? DateTime.parse(json['returnDate'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
