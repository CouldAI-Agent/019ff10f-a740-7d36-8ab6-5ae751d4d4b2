import 'dart:convert';

enum CardType { bank, discount, transport, other }

class WalletCard {
  final String id;
  final String name;
  final CardType type;
  final String? barcodeData;
  final String? nfcData;
  final String? cardNumber;
  final String? expirationDate;
  final String? notes;

  WalletCard({
    required this.id,
    required this.name,
    required this.type,
    this.barcodeData,
    this.nfcData,
    this.cardNumber,
    this.expirationDate,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'barcodeData': barcodeData,
      'nfcData': nfcData,
      'cardNumber': cardNumber,
      'expirationDate': expirationDate,
      'notes': notes,
    };
  }

  factory WalletCard.fromMap(Map<String, dynamic> map) {
    return WalletCard(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: CardType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => CardType.other,
      ),
      barcodeData: map['barcodeData'],
      nfcData: map['nfcData'],
      cardNumber: map['cardNumber'],
      expirationDate: map['expirationDate'],
      notes: map['notes'],
    );
  }

  String toJson() => json.encode(toMap());

  factory WalletCard.fromJson(String source) => WalletCard.fromMap(json.decode(source));
}
