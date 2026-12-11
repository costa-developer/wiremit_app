import '../../domain/models.dart';

/// Looks a raw JSON string up in [table]. Unknown values fail loudly with
/// a clear message instead of silently becoming a wrong default.
T parseEnum<T>(Map<String, T> table, Object? raw, String field) {
  final value = table[raw];
  if (value == null) throw FormatException('Unknown $field: $raw');
  return value;
}

const _cardStatuses = {
  'active': CardStatus.active,
  'frozen': CardStatus.frozen,
};

const _identityStatuses = {
  'not_started': IdentityStatus.notStarted,
  'in_review': IdentityStatus.inReview,
  'verified': IdentityStatus.verified,
};

class CustomerDto {
  const CustomerDto({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneMasked,
  });

  factory CustomerDto.fromJson(Map<String, dynamic> json) => CustomerDto(
        id: json['id'] as String,
        firstName: json['first_name'] as String,
        lastName: json['last_name'] as String,
        phoneMasked: json['phone_masked'] as String,
      );

  final String id;
  final String firstName;
  final String lastName;
  final String phoneMasked;

  Customer toDomain() => Customer(
        id: id,
        firstName: firstName,
        lastName: lastName,
        phoneMasked: phoneMasked,
      );
}

class BalanceDto {
  const BalanceDto({
    required this.amountMinor,
    required this.currency,
    required this.updatedAt,
  });

  factory BalanceDto.fromJson(Map<String, dynamic> json) => BalanceDto(
        amountMinor: json['amount_minor'] as int,
        currency: json['currency'] as String,
        updatedAt: json['updated_at'] as String,
      );

  final int amountMinor;
  final String currency;
  final String updatedAt;

  Balance toDomain() => Balance(
        minorUnits: amountMinor,
        currency: currency,
        updatedAt: DateTime.parse(updatedAt),
      );
}

class CardDto {
  const CardDto({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiryMonth,
    required this.expiryYear,
    required this.holderName,
    required this.status,
  });

  factory CardDto.fromJson(Map<String, dynamic> json) => CardDto(
        id: json['id'] as String,
        brand: json['brand'] as String,
        last4: json['last4'] as String,
        expiryMonth: json['expiry_month'] as int,
        expiryYear: json['expiry_year'] as int,
        holderName: json['holder_name'] as String,
        status: json['status'] as String,
      );

  final String id;
  final String brand;
  final String last4;
  final int expiryMonth;
  final int expiryYear;
  final String holderName;
  final String status;

  WiremitCard toDomain() => WiremitCard(
        id: id,
        brand: brand,
        last4: last4,
        expiryMonth: expiryMonth,
        expiryYear: expiryYear,
        holderName: holderName,
        status: parseEnum(_cardStatuses, status, 'card status'),
      );
}

class DashboardDto {
  const DashboardDto({
    required this.customer,
    required this.balance,
    required this.card,
    required this.identityStatus,
  });

  factory DashboardDto.fromJson(Map<String, dynamic> json) => DashboardDto(
        customer:
            CustomerDto.fromJson(json['customer'] as Map<String, dynamic>),
        balance: BalanceDto.fromJson(json['balance'] as Map<String, dynamic>),
        card: CardDto.fromJson(json['card'] as Map<String, dynamic>),
        identityStatus: json['identity_status'] as String,
      );

  final CustomerDto customer;
  final BalanceDto balance;
  final CardDto card;
  final String identityStatus;

  DashboardData toDomain() => DashboardData(
        customer: customer.toDomain(),
        balance: balance.toDomain(),
        card: card.toDomain(),
        identityStatus:
            parseEnum(_identityStatuses, identityStatus, 'identity status'),
      );
}
