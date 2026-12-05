enum CardNetwork {
  meeza,
  visa,
  mastercard,
  amex,
  discover,
  jcb,
  unionPay,
  unknown,
}

class BinDetector {
  static CardNetwork detectNetwork(String cardNumber) {
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return CardNetwork.unknown;

    if (digits.length >= 6) {
      final bin6 = int.tryParse(digits.substring(0, 6));
      if (bin6 != null) {
        if (bin6 >= 507803 && bin6 <= 507810) {
          return CardNetwork.meeza;
        }
        if (bin6 >= 222100 && bin6 <= 272099) {
          return CardNetwork.mastercard;
        }
        if ((bin6 >= 622126 && bin6 <= 622925) ||
            (bin6 >= 644000 && bin6 <= 649999)) {
          return CardNetwork.discover;
        }
        if (bin6 >= 352800 && bin6 <= 358999) {
          return CardNetwork.jcb;
        }
      }
    }

    if (digits.startsWith('4')) return CardNetwork.visa;

    if (digits.length >= 2) {
      final prefix2 = int.tryParse(digits.substring(0, 2)) ?? 0;
      if (prefix2 >= 51 && prefix2 <= 55) return CardNetwork.mastercard;
      if (prefix2 == 34 || prefix2 == 37) return CardNetwork.amex;
      if (prefix2 == 62) return CardNetwork.unionPay;
      if (prefix2 == 65) return CardNetwork.discover;
    }

    if (digits.startsWith('6011')) return CardNetwork.discover;

    return CardNetwork.unknown;
  }

  static String networkLabel(CardNetwork network, {bool arabic = false}) {
    switch (network) {
      case CardNetwork.meeza:
        return arabic ? 'ميزة (Meeza)' : 'Meeza';
      case CardNetwork.visa:
        return arabic ? 'فيزا (Visa)' : 'Visa';
      case CardNetwork.mastercard:
        return arabic ? 'ماستركارد (Mastercard)' : 'Mastercard';
      case CardNetwork.amex:
        return arabic ? 'أمريكان إكسبريس' : 'American Express';
      case CardNetwork.discover:
        return 'Discover';
      case CardNetwork.jcb:
        return 'JCB';
      case CardNetwork.unionPay:
        return 'UnionPay';
      case CardNetwork.unknown:
        return arabic ? 'بطاقة أخرى' : 'Card';
    }
  }
}
