import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/currency.dart';
import '../services/rate_service.dart';
import '../widgets/currency_row.dart';
import '../widgets/currency_picker.dart';
import '../widgets/num_pad.dart';
import '../widgets/status_bar.dart';

class ConverterScreen extends StatefulWidget {
  final RateService rateService;

  const ConverterScreen({super.key, required this.rateService});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen>
    with WidgetsBindingObserver {
  Currency _fromCurrency = supportedCurrencies.firstWhere((c) => c.code == 'EUR');
  Currency _toCurrency = supportedCurrencies.firstWhere((c) => c.code == 'CZK');

  String _input = '0';
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshRates();
    }
  }

  Future<void> _refreshRates() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    try {
      await widget.rateService.fetchAllRates();
    } catch (_) {
      // silently fail -- user can tap refresh again
    }
    if (mounted) {
      setState(() => _isRefreshing = false);
    }
  }

  double get _inputValue {
    return double.tryParse(_input.replaceAll(',', '.')) ?? 0;
  }

  String get _convertedAmount {
    final rate = widget.rateService.getRate(_fromCurrency, _toCurrency);
    final result = _inputValue * rate;

    if (result == 0) return '0';

    if (result >= 1000000) {
      return _formatNumber(result, 0);
    } else if (result >= 100) {
      return _formatNumber(result, 2);
    } else if (result >= 1) {
      return _formatNumber(result, 2);
    } else if (result >= 0.01) {
      return _formatNumber(result, 4);
    } else {
      return _formatNumber(result, 8);
    }
  }

  String _formatNumber(double value, int decimals) {
    final parts = value.toStringAsFixed(decimals).split('.');
    final intPart = parts[0];

    final buffer = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(intPart[i]);
    }

    if (decimals > 0 && parts.length > 1) {
      String decPart = parts[1];
      decPart = decPart.replaceAll(RegExp(r'0+$'), '');
      if (decPart.isNotEmpty) {
        buffer.write(',');
        buffer.write(decPart);
      }
    }

    return buffer.toString();
  }

  String get _displayInput {
    if (_input == '0') return '0';

    final hasDecimal = _input.contains(',');
    final parts = _input.split(',');
    final intPart = parts[0];

    final buffer = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(intPart[i]);
    }

    if (hasDecimal) {
      buffer.write(',');
      if (parts.length > 1) {
        buffer.write(parts[1]);
      }
    }

    return buffer.toString();
  }

  void _onDigit(String digit) {
    setState(() {
      if (_input == '0') {
        _input = digit;
      } else {
        if (_input.length >= 15) return;
        _input += digit;
      }
    });
  }

  void _onDecimal() {
    setState(() {
      if (!_input.contains(',')) {
        _input += ',';
      }
    });
  }

  void _onBackspace() {
    setState(() {
      if (_input.length <= 1) {
        _input = '0';
      } else {
        _input = _input.substring(0, _input.length - 1);
      }
    });
  }

  void _onClear() {
    setState(() {
      _input = '0';
    });
  }

  void _onSwap() {
    setState(() {
      final rate = widget.rateService.getRate(_fromCurrency, _toCurrency);
      final converted = _inputValue * rate;

      final temp = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = temp;

      if (converted == 0) {
        _input = '0';
      } else {
        String raw;
        if (converted >= 1000000) {
          raw = converted.toStringAsFixed(0);
        } else if (converted >= 1) {
          raw = converted.toStringAsFixed(2);
        } else if (converted >= 0.01) {
          raw = converted.toStringAsFixed(4);
        } else {
          raw = converted.toStringAsFixed(8);
        }
        raw = raw.replaceAll(RegExp(r'\.?0+$'), '');
        _input = raw.replaceAll('.', ',');
      }
    });
  }

  void _onCopy() {
    final text = '$_displayInput ${_fromCurrency.code} = $_convertedAmount ${_toCurrency.code}';
    Clipboard.setData(ClipboardData(text: text));
  }

  void _showCurrencyPicker(bool isFrom) {
    final current = isFrom ? _fromCurrency : _toCurrency;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => CurrencyPicker(
        selected: current,
        onSelect: (currency) {
          setState(() {
            if (isFrom) {
              _fromCurrency = currency;
              if (_fromCurrency == _toCurrency) {
                _toCurrency = current;
              }
            } else {
              _toCurrency = currency;
              if (_toCurrency == _fromCurrency) {
                _fromCurrency = current;
              }
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(
        bottom: false,
        child: isLandscape ? _buildLandscape() : _buildPortrait(),
      ),
    );
  }

  Widget _buildPortrait() {
    return Column(
      children: [
        CurrencyRow(
          currency: _fromCurrency,
          amount: _displayInput,
          isSource: true,
          onTapCurrency: () => _showCurrencyPicker(true),
        ),
        Container(height: 1, color: Colors.black38),
        CurrencyRow(
          currency: _toCurrency,
          amount: _convertedAmount,
          isSource: false,
          onTapCurrency: () => _showCurrencyPicker(false),
        ),
        Container(height: 1, color: Colors.black38),
        Expanded(
          child: NumPad(
            onDigit: _onDigit,
            onBackspace: _onBackspace,
            onClear: _onClear,
            onSwap: _onSwap,
            onDecimal: _onDecimal,
            onCopy: _onCopy,
          ),
        ),
        if (_isRefreshing)
          const LinearProgressIndicator(
            color: Color(0xFFF5A623),
            backgroundColor: Color(0xFF333333),
            minHeight: 2,
          ),
        StatusBar(
          rateService: widget.rateService,
          from: _fromCurrency,
          to: _toCurrency,
          onRefresh: _refreshRates,
        ),
      ],
    );
  }

  Widget _buildLandscape() {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    Expanded(
                      child: CurrencyRow(
                        currency: _fromCurrency,
                        amount: _displayInput,
                        isSource: true,
                        onTapCurrency: () => _showCurrencyPicker(true),
                        compact: true,
                      ),
                    ),
                    Container(height: 1, color: Colors.black38),
                    Expanded(
                      child: CurrencyRow(
                        currency: _toCurrency,
                        amount: _convertedAmount,
                        isSource: false,
                        onTapCurrency: () => _showCurrencyPicker(false),
                        compact: true,
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, color: Colors.black38),
              Expanded(
                flex: 7,
                child: NumPad(
                  onDigit: _onDigit,
                  onBackspace: _onBackspace,
                  onClear: _onClear,
                  onSwap: _onSwap,
                  onDecimal: _onDecimal,
                  onCopy: _onCopy,
                  compact: true,
                ),
              ),
            ],
          ),
        ),
        if (_isRefreshing)
          const LinearProgressIndicator(
            color: Color(0xFFF5A623),
            backgroundColor: Color(0xFF333333),
            minHeight: 2,
          ),
        StatusBar(
          rateService: widget.rateService,
          from: _fromCurrency,
          to: _toCurrency,
          onRefresh: _refreshRates,
        ),
      ],
    );
  }
}
