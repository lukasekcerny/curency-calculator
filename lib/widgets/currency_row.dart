import 'package:flutter/material.dart';
import '../models/currency.dart';

class CurrencyRow extends StatelessWidget {
  final Currency currency;
  final String amount;
  final bool isSource;
  final VoidCallback onTapCurrency;
  final bool compact;

  const CurrencyRow({
    super.key,
    required this.currency,
    required this.amount,
    required this.isSource,
    required this.onTapCurrency,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final vPad = compact ? 8.0 : 20.0;
    final hPad = compact ? 12.0 : 20.0;
    final fontSize = compact ? 32.0 : 44.0;
    final badgeSize = compact ? 28.0 : 36.0;
    final emojiSize = compact ? 16.0 : 22.0;
    final cryptoEmojiSize = compact ? 14.0 : 18.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
      color: isSource ? const Color(0xFF1A1A1A) : const Color(0xFF222222),
      child: Row(
        children: [
          GestureDetector(
            onTap: onTapCurrency,
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                _buildCurrencyBadge(badgeSize, emojiSize, cryptoEmojiSize),
                const SizedBox(width: 8),
                Text(
                  currency.code,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.grey[600],
                  size: 18,
                ),
              ],
            ),
          ),
          const Spacer(),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                amount,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w300,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyBadge(double size, double emojiSize, double cryptoEmojiSize) {
    if (currency.type == AssetType.fiat) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey[800],
        ),
        alignment: Alignment.center,
        child: Text(
          currency.emoji,
          style: TextStyle(fontSize: emojiSize),
        ),
      );
    }

    Color bgColor;
    switch (currency.code) {
      case 'BTC':
        bgColor = const Color(0xFFF7931A);
      case 'ETH':
        bgColor = const Color(0xFF627EEA);
      case 'SOL':
        bgColor = const Color(0xFF9945FF);
      case 'KAS':
        bgColor = const Color(0xFF49EACB);
      default:
        bgColor = Colors.grey;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bgColor,
      ),
      alignment: Alignment.center,
      child: Text(
        currency.emoji,
        style: TextStyle(fontSize: cryptoEmojiSize, color: Colors.white),
      ),
    );
  }
}
