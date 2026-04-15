enum AssetType { fiat, crypto }

class Currency {
  final String code;
  final String label;
  final AssetType type;
  final String emoji;
  final String? coinGeckoId;

  const Currency({
    required this.code,
    required this.label,
    required this.type,
    required this.emoji,
    this.coinGeckoId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Currency &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;
}

const List<Currency> supportedCurrencies = [
  Currency(
    code: 'CZK',
    label: 'Česká koruna',
    type: AssetType.fiat,
    emoji: '🇨🇿',
  ),
  Currency(
    code: 'EUR',
    label: 'Euro',
    type: AssetType.fiat,
    emoji: '🇪🇺',
  ),
  Currency(
    code: 'USD',
    label: 'US Dollar',
    type: AssetType.fiat,
    emoji: '🇺🇸',
  ),
  Currency(
    code: 'BTC',
    label: 'Bitcoin',
    type: AssetType.crypto,
    emoji: '₿',
    coinGeckoId: 'bitcoin',
  ),
  Currency(
    code: 'ETH',
    label: 'Ethereum',
    type: AssetType.crypto,
    emoji: 'Ξ',
    coinGeckoId: 'ethereum',
  ),
  Currency(
    code: 'SOL',
    label: 'Solana',
    type: AssetType.crypto,
    emoji: '◎',
    coinGeckoId: 'solana',
  ),
  Currency(
    code: 'KAS',
    label: 'Kaspa',
    type: AssetType.crypto,
    emoji: '₭',
    coinGeckoId: 'kaspa',
  ),
];
