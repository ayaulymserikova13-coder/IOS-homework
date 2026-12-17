import 'dart:async';

import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/product_card.dart';
import '../widgets/product_photo.dart';

class HomeScreen extends StatefulWidget {
  final ApiService api;
  const HomeScreen(this.api, {super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  final search = TextEditingController();
  Timer? timer;
  String query = '';
  String? category, error;
  List<Product>? products;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    timer?.cancel();
    search.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() => error = null);
    try {
      final result = await widget.api.fetchProducts();
      if (!mounted) return;
      setState(() {
        products = result;
        if (!result.any((p) => p.category == category)) category = null;
      });
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is String ? e : 'Unable to load the collection.',
        );
      }
    }
  }

  void reset() {
    timer?.cancel();
    search.clear();
    setState(() {
      query = '';
      category = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final all = products;
    final visible =
        all
            ?.where(
              (p) =>
                  (category == null || p.category == category) &&
                  p.title.toLowerCase().contains(query),
            )
            .toList() ??
        [];
    final filters = <String?>[
      null,
      ...categories.keys.where(
        (key) => all?.any((p) => p.category == key) ?? false,
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CHIC',
          style: TextStyle(
            fontFamily: 'serif',
            letterSpacing: 6,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (MediaQuery.textScalerOf(context).scale(14) < 20)
            const Padding(
              padding: EdgeInsets.only(right: 18),
              child: Text(
                'THE COLLECTION',
                style: TextStyle(fontSize: 11, letterSpacing: 1.6),
              ),
            ),
        ],
      ),
      body: error != null
          ? StoreMessage(
              error ?? 'Unavailable',
              'Retry',
              load,
              Icons.cloud_off_outlined,
            )
          : all == null
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, box) => Column(
                children: [
                  if (box.maxHeight > 85)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: TextField(
                        controller: search,
                        decoration: InputDecoration(
                          hintText: 'Search the collection',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: ValueListenableBuilder(
                            valueListenable: search,
                            builder: (_, value, _) => value.text.isEmpty
                                ? const SizedBox.shrink()
                                : IconButton(
                                    icon: const Icon(Icons.close),
                                    onPressed: () {
                                      timer?.cancel();
                                      search.clear();
                                      setState(() => query = '');
                                    },
                                  ),
                          ),
                        ),
                        onChanged: (value) {
                          timer?.cancel();
                          timer = Timer(
                            const Duration(milliseconds: 400),
                            () => setState(
                              () => query = value.trim().toLowerCase(),
                            ),
                          );
                        },
                      ),
                    ),
                  if (box.maxHeight > 175)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          for (final key in filters)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                shape: const StadiumBorder(),
                                side: BorderSide.none,
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerLow,
                                showCheckmark: false,
                                label: Text(categories[key] ?? 'All'),
                                selected: category == key,
                                onSelected: (_) =>
                                    setState(() => category = key),
                              ),
                            ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: visible.isEmpty
                        ? StoreMessage(
                            'No matching pieces',
                            'Clear filters',
                            reset,
                            Icons.search_off,
                          )
                        : RefreshIndicator(
                            onRefresh: load,
                            child: ProductGrid(visible, 'home'),
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
