import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/currency.dart';
import '../services/rate_service.dart';

class StatusBar extends StatelessWidget {
  final RateService rateService;
  final Currency from;
  final Currency to;
  final VoidCallback onRefresh;

  const StatusBar({
    super.key,
    required this.rateService,
    required this.from,
    required this.to,
    required this.onRefresh,
  });

  void _showInfoSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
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
            const SizedBox(height: 20),
            _InfoTile(
              icon: Icons.share_rounded,
              label: 'Sdílet aplikaci',
              onTap: () {
                Navigator.of(context).pop();
                SharePlus.instance.share(
                  ShareParams(
                    text: 'Převodník měn -- stáhni si ho na Google Play:\nhttps://play.google.com/store/apps/details?id=com.lukys.currency_converter',
                  ),
                );
              },
            ),
            const Divider(color: Color(0xFF333333), height: 1),
            _InfoTile(
              icon: Icons.privacy_tip_outlined,
              label: 'Zásady ochrany osobních údajů',
              onTap: () {
                Navigator.of(context).pop();
                // TODO: open privacy policy URL
              },
            ),
            _InfoTile(
              icon: Icons.description_outlined,
              label: 'Podmínky použití',
              onTap: () {
                Navigator.of(context).pop();
                // TODO: open terms of use URL
              },
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rateString = rateService.getRateString(from, to);
    final lastUpdated = rateService.lastUpdated;
    final timeString = lastUpdated != null
        ? DateFormat('dd.MM.yy HH:mm').format(lastUpdated)
        : '—';

    return Container(
      color: const Color(0xFF1A1A1A),
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.of(context).padding.bottom + 8,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onRefresh,
            child: Icon(
              Icons.refresh,
              color: Colors.grey[500],
              size: 20,
            ),
          ),
          const Spacer(),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                timeString,
                style: const TextStyle(
                  color: Color(0xFFF5A623),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '1 ${from.code} = $rateString ${to.code}',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _showInfoSheet(context),
            child: Icon(
              Icons.info_outline,
              color: Colors.grey[500],
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70, size: 22),
      title: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
    );
  }
}
