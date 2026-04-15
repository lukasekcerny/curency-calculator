import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/currency.dart';

class RateService {
  Map<String, double> _fiatRates = {};
  Map<String, double> _cryptoRatesUsd = {};
  DateTime? lastUpdated;

  bool get hasRates => _fiatRates.isNotEmpty && _cryptoRatesUsd.isNotEmpty;

  Future<void> fetchAllRates() async {
    await Future.wait([
      _fetchFiatRates(),
      _fetchCryptoRates(),
    ]);
    lastUpdated = DateTime.now();
  }

  Future<void> _fetchFiatRates() async {
    final uri = Uri.parse(
      'https://api.frankfurter.dev/v1/latest?base=USD',
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Frankfurter error: ${res.statusCode}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final rates = data['rates'] as Map<String, dynamic>;

    _fiatRates = {'USD': 1.0};
    for (final entry in rates.entries) {
      _fiatRates[entry.key] = (entry.value as num).toDouble();
    }
  }

  Future<void> _fetchCryptoRates() async {
    final cryptoCurrencies = supportedCurrencies
        .where((c) => c.type == AssetType.crypto)
        .toList();

    final ids = cryptoCurrencies.map((c) => c.coinGeckoId!).join(',');
    final uri = Uri.parse(
      'https://api.coingecko.com/api/v3/simple/price'
      '?ids=$ids&vs_currencies=usd',
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('CoinGecko error: ${res.statusCode}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    _cryptoRatesUsd = {};
    for (final currency in cryptoCurrencies) {
      final coinData = data[currency.coinGeckoId] as Map<String, dynamic>?;
      if (coinData != null && coinData['usd'] != null) {
        _cryptoRatesUsd[currency.code] =
            (coinData['usd'] as num).toDouble();
      }
    }
  }

  double getRate(Currency from, Currency to) {
    if (from == to) return 1.0;

    final fromUsd = _toUsd(from);
    final toUsd = _toUsd(to);

    if (fromUsd == 0 || toUsd == 0) return 0;
    return toUsd / fromUsd;
  }

  /// Returns how many units of [currency] you get per 1 USD.
  /// For crypto, returns 1/priceInUsd (since priceInUsd is how many USD per 1 crypto).
  double _toUsd(Currency currency) {
    if (currency.type == AssetType.fiat) {
      return _fiatRates[currency.code] ?? 0;
    } else {
      final priceInUsd = _cryptoRatesUsd[currency.code] ?? 0;
      if (priceInUsd == 0) return 0;
      return 1.0 / priceInUsd;
    }
  }

  String getRateString(Currency from, Currency to) {
    final rate = getRate(from, to);
    if (rate == 0) return '—';

    String result;
    if (rate >= 1000) {
      result = rate.toStringAsFixed(0);
    } else if (rate >= 1) {
      result = rate.toStringAsFixed(2);
    } else if (rate >= 0.01) {
      result = rate.toStringAsFixed(4);
    } else {
      result = rate.toStringAsFixed(8);
    }
    return result.replaceAll('.', ',');
  }
}
