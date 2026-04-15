import 'package:flutter/material.dart';

class NumPad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onSwap;
  final VoidCallback onDecimal;
  final VoidCallback onCopy;
  final bool compact;

  const NumPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    required this.onSwap,
    required this.onDecimal,
    required this.onCopy,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = compact ? 20.0 : 26.0;
    final fontSize = compact ? 20.0 : 26.0;

    return Container(
      color: const Color(0xFF2A2A2A),
      child: Column(
        children: [
          _buildRow([
            _PadButton(label: 'C', onTap: onClear, type: _ButtonType.function, fontSize: fontSize, iconSize: iconSize),
            _PadButton(icon: Icons.backspace_outlined, onTap: onBackspace, type: _ButtonType.function, fontSize: fontSize, iconSize: iconSize),
            _PadButton(icon: Icons.swap_vert, onTap: onSwap, type: _ButtonType.function, fontSize: fontSize, iconSize: iconSize),
            _PadButton(icon: Icons.copy_rounded, onTap: onCopy, type: _ButtonType.function, fontSize: fontSize, iconSize: iconSize),
          ]),
          _buildRow([
            _PadButton(label: '7', onTap: () => onDigit('7'), fontSize: fontSize, iconSize: iconSize),
            _PadButton(label: '8', onTap: () => onDigit('8'), fontSize: fontSize, iconSize: iconSize),
            _PadButton(label: '9', onTap: () => onDigit('9'), fontSize: fontSize, iconSize: iconSize),
          ]),
          _buildRow([
            _PadButton(label: '4', onTap: () => onDigit('4'), fontSize: fontSize, iconSize: iconSize),
            _PadButton(label: '5', onTap: () => onDigit('5'), fontSize: fontSize, iconSize: iconSize),
            _PadButton(label: '6', onTap: () => onDigit('6'), fontSize: fontSize, iconSize: iconSize),
          ]),
          _buildRow([
            _PadButton(label: '1', onTap: () => onDigit('1'), fontSize: fontSize, iconSize: iconSize),
            _PadButton(label: '2', onTap: () => onDigit('2'), fontSize: fontSize, iconSize: iconSize),
            _PadButton(label: '3', onTap: () => onDigit('3'), fontSize: fontSize, iconSize: iconSize),
          ]),
          _buildRow([
            _PadButton(label: '0', onTap: () => onDigit('0'), fontSize: fontSize, iconSize: iconSize),
            _PadButton(label: ',', onTap: onDecimal, fontSize: fontSize, iconSize: iconSize),
            _PadButton(label: '00', onTap: () { onDigit('0'); onDigit('0'); }, fontSize: fontSize, iconSize: iconSize),
          ]),
        ],
      ),
    );
  }

  Widget _buildRow(List<Widget> children) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children
            .map((child) => Expanded(child: child))
            .toList(),
      ),
    );
  }
}

enum _ButtonType { digit, function }

class _PadButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final _ButtonType type;
  final double fontSize;
  final double iconSize;

  const _PadButton({
    this.label,
    this.icon,
    required this.onTap,
    this.type = _ButtonType.digit,
    this.fontSize = 26,
    this.iconSize = 26,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = type == _ButtonType.function
        ? const Color(0xFF3D3D3D)
        : const Color(0xFF2A2A2A);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: const Color(0xFF1A1A1A), width: 0.5),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.white12,
          highlightColor: Colors.white10,
          child: Center(
            child: icon != null
                ? Icon(icon, color: Colors.white, size: iconSize)
                : Text(
                    label ?? '',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
