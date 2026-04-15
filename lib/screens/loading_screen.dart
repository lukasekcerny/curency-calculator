import 'package:flutter/material.dart';
import '../services/rate_service.dart';
import 'converter_screen.dart';

class LoadingScreen extends StatefulWidget {
  final RateService rateService;

  const LoadingScreen({super.key, required this.rateService});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  String _status = 'Načítání kurzů...';
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadRates();
  }

  Future<void> _loadRates() async {
    try {
      setState(() {
        _status = 'Načítání kurzů měn...';
        _hasError = false;
      });

      await widget.rateService.fetchAllRates();

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ConverterScreen(rateService: widget.rateService),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = 'Chyba: Nepodařilo se načíst kurzy.\nZkontrolujte připojení k internetu.';
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '💱',
                style: TextStyle(fontSize: 64),
              ),
              const SizedBox(height: 24),
              const Text(
                'Převodník měn',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              if (!_hasError)
                const CircularProgressIndicator(
                  color: Color(0xFFF5A623),
                ),
              const SizedBox(height: 20),
              Text(
                _status,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _hasError ? Colors.redAccent : Colors.grey[400],
                  fontSize: 14,
                ),
              ),
              if (_hasError) ...[
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _loadRates,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5A623),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Zkusit znovu'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
