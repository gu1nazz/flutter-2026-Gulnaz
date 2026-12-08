import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'catalogue_model.dart';
import 'widgets/catalogue_body.dart';

/// Search Open Library. Typing is debounced in the model; Done searches now.
class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: context.read<CatalogueModel>().query);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _showPopular() {
    final model = context.read<CatalogueModel>();
    _search.text = model.initialQuery;
    model.reset();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.read<CatalogueModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Books')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _search,
              decoration: const InputDecoration(
                hintText: 'Title or author',
                prefixIcon: Icon(Icons.search),
              ),
              textInputAction: TextInputAction.search,
              onChanged: model.onQueryChanged,
              onSubmitted: (_) => model.load(),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          Expanded(child: CatalogueBody(onClearSearch: _showPopular)),
        ],
      ),
    );
  }
}
