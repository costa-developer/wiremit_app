import '../../domain/models.dart';
import 'dashboard_dto.dart' show parseEnum;

const _statuses = {
  'pending': ActivityStatus.pending,
  'paid': ActivityStatus.paid,
  'failed': ActivityStatus.failed,
  'cancelled': ActivityStatus.cancelled,
};

const _directions = {
  'in': ActivityDirection.incoming,
  'out': ActivityDirection.outgoing,
};

class ActivityDto {
  const ActivityDto({
    required this.id,
    required this.counterparty,
    required this.amountMinor,
    required this.currency,
    required this.direction,
    required this.status,
    required this.createdAt,
  });

  factory ActivityDto.fromJson(Map<String, dynamic> json) => ActivityDto(
        id: json['id'] as String,
        counterparty: json['counterparty'] as String,
        amountMinor: json['amount_minor'] as int,
        currency: json['currency'] as String,
        direction: json['direction'] as String,
        status: json['status'] as String,
        createdAt: json['created_at'] as String,
      );

  final String id;
  final String counterparty;
  final int amountMinor;
  final String currency;
  final String direction;
  final String status;
  final String createdAt;

  ActivityItem toDomain() => ActivityItem(
        id: id,
        counterparty: counterparty,
        minorUnits: amountMinor,
        currency: currency,
        direction: parseEnum(_directions, direction, 'activity direction'),
        status: parseEnum(_statuses, status, 'activity status'),
        createdAt: DateTime.parse(createdAt),
      );
}
