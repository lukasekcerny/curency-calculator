import 'package:flutter/material.dart';
import '../models/currency.dart';

class CurrencyPicker extends StatelessWidget {
  final Currency selected;
  final Currency? exclude;
  final void Function(Currency) onSelect;

  const CurrencyPicker({
    super.key,
    required this.selected,
    this.exclude,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final fiatCurrencies =
        supportedCurrencies.where((c) => c.type == AssetType.fiat).toList();
    final cryptoCurrencies =
        supportedCurrencies.where((c) => c.type == AssetType.crypto).toList();

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF222222),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[600],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Vyberte měnu',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          _buildSectionHeader('Fiat měny'),
          ...fiatCurrencies.map((c) => _buildCurrencyTile(context, c)),
          _buildSectionHeader('Kryptoměny'),
          ...cryptoCurrencies.map((c) => _buildCurrencyTile(context, c)),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencyTile(BuildContext context, Currency currency) {
    final isSelected = currency == selected;

    return ListTile(
      leading: _buildIcon(currency),
      title: Text(
        currency.code,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        currency.label,
        style: TextStyle(color: Colors.grey[400], fontSize: 13),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: Color(0xFFF5A623))
          : null,
      onTap: () {
        onSelect(currency);
        Navigator.of(context).pop();
      },
    );
  }

  Widget _buildIcon(Currency currency) {
    if (currency.type == AssetType.fiat) {
      return CircleAvatar(
        backgroundColor: Colors.grey[800],
        child: Text(currency.emoji, style: const TextStyle(fontSize: 20)),
      );
    }

    Color bgColor;
    switch (currency.code) {
      case 'BTC':
        bgColor = const Color(0xFFF7931A);
        break;
      case 'ETH':
        bgColor = const Color(0xFF627EEA);
        break;
      case 'SOL':
        bgColor = const Color(0xFF9945FF);
        break;
      case 'KAS':
        bgColor = const Color(0xFF49EACB);
        break;
      default:
        bgColor = Colors.grey;
    }

    return CircleAvatar(
      backgroundColor: bgColor,
      child: Text(
        currency.emoji,
        style: const TextStyle(fontSize: 18, color: Colors.white),
      ),
    );
  }
}
