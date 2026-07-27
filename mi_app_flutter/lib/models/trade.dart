class Trade {
  final int id;

  final int tenantId;

  final int fromUserId;
  final String fromUsername;

  final int toUserId;
  final String toUsername;

  final int requestedFiguritaId;
  final String requestedFiguritaName;

  final int? offeredFiguritaId;
  final String? offeredFiguritaName;

  final String status;

  final DateTime createdAt;
  final DateTime updatedAt;

  final DateTime? completedAt;

  Trade({
    required this.id,
    required this.tenantId,
    required this.fromUserId,
    required this.fromUsername,
    required this.toUserId,
    required this.toUsername,
    required this.requestedFiguritaId,
    required this.requestedFiguritaName,
    this.offeredFiguritaId,
    this.offeredFiguritaName,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });

  factory Trade.fromJson(Map<String, dynamic> json) {
    return Trade(
      id: json["id"],
      tenantId: json["tenant_id"],
      fromUserId: json["from_user_id"],
      fromUsername: json["from_username"] ?? "",
      toUserId: json["to_user_id"],
      toUsername: json["to_username"] ?? "",
      requestedFiguritaId: json["requested_figurita_id"],
      requestedFiguritaName: json["requested_figurita_name"] ?? "",
      offeredFiguritaId: json["offered_figurita_id"],
      offeredFiguritaName: json["offered_figurita_name"],
      status: json["status"],
      createdAt: DateTime.parse(json["created_at"]),
      updatedAt: DateTime.parse(json["updated_at"]),
      completedAt: json["completed_at"] != null
          ? DateTime.parse(json["completed_at"])
          : null,
    );
  }
}
