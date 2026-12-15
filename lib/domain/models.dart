// Domain models: what the screens use. No JSON in here.

enum CardStatus { active, frozen }

enum WalletStatus { notAdded, appleWallet, googleWallet }

enum IdentityStatus { notStarted, inReview, verified }

enum ActivityStatus { pending, paid, failed, cancelled }

enum ActivityDirection { incoming, outgoing }

class Customer {
  const Customer({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneMasked,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String phoneMasked;

  String get fullName => '$firstName $lastName';
}

class Balance {
  const Balance({
    required this.minorUnits,
    required this.currency,
    required this.updatedAt,
  });

  /// Money in cents.
  final int minorUnits;
  final String currency;
  final DateTime updatedAt;
}

class WiremitCard {
  const WiremitCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiryMonth,
    required this.expiryYear,
    required this.holderName,
    required this.status,
    this.walletStatus = WalletStatus.notAdded,
  });

  final String id;
  final String brand;
  final String last4;
  final int expiryMonth;

  /// Two digits, for example 29 for 2029.
  final int expiryYear;
  final String holderName;
  final CardStatus status;
  final WalletStatus walletStatus;

  String get expiryLabel =>
      '${expiryMonth.toString().padLeft(2, '0')}/'
      '${expiryYear.toString().padLeft(2, '0')}';

  bool get isInWallet => walletStatus != WalletStatus.notAdded;

  WiremitCard copyWith({CardStatus? status, WalletStatus? walletStatus}) {
    return WiremitCard(
      id: id,
      brand: brand,
      last4: last4,
      expiryMonth: expiryMonth,
      expiryYear: expiryYear,
      holderName: holderName,
      status: status ?? this.status,
      walletStatus: walletStatus ?? this.walletStatus,
    );
  }
}

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.counterparty,
    required this.minorUnits,
    required this.currency,
    required this.direction,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String counterparty;
  final int minorUnits;
  final String currency;
  final ActivityDirection direction;
  final ActivityStatus status;
  final DateTime createdAt;
}

class DashboardData {
  const DashboardData({
    required this.customer,
    required this.balance,
    required this.card,
    required this.identityStatus,
  });

  final Customer customer;
  final Balance balance;
  final WiremitCard card;
  final IdentityStatus identityStatus;

  /// TODO: drop the demo card once the API returns several cards.
  List<WiremitCard> get cards => [
        card,
        WiremitCard(
          id: "demo-2",
          brand: card.brand,
          last4: "9021",
          expiryMonth: 3,
          expiryYear: 28,
          holderName: card.holderName,
          status: card.status,
        ),
      ];

  DashboardData copyWith({WiremitCard? card, IdentityStatus? identityStatus}) {
    return DashboardData(
      customer: customer,
      balance: balance,
      card: card ?? this.card,
      identityStatus: identityStatus ?? this.identityStatus,
    );
  }
}
