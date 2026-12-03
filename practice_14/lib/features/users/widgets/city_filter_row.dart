import 'package:flutter/material.dart';

/// Shown when a city filter from Settings is active.
class CityFilterRow extends StatelessWidget {
  const CityFilterRow({required this.city, super.key});

  final String city;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: const Icon(Icons.filter_alt),
      title: Text('City: $city'),
    );
  }
}
