import 'package:flutter/material.dart';
import '../utils/money_formatter.dart';

class MoneyText extends StatelessWidget {
  final dynamic amount;
  final TextStyle? style;
  final bool isCompact;

  const MoneyText({
    super.key,
    required this.amount,
    this.style,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = isCompact
        ? MoneyFormatter.formatCompact(amount)
        : MoneyFormatter.format(amount);

    return Text(
      text,
      style: style ?? Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
