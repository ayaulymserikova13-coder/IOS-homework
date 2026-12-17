import 'dart:async';

import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import '../widgets/product_photo.dart';

class HomeScreen extends StatefulWidget {
  final ApiService api;
  const HomeScreen(this.api, {super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  final scroll = ScrollController();
  final filtersScroll = ScrollController();
  bool searching = false;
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
    scroll.dispose();
    filtersScroll.dispose();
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
    if (filtersScroll.hasClients) filtersScroll.jumpTo(0);
    setState(() {
      query = '';
      category = null;
    });
  }

  void toggleSearch() {
    timer?.cancel();
    search.clear();
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      query = '';
      searching = !searching;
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
    final colors = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    final height = (size.width * .73).clamp(
      160.0,
      (size.height * .4).clamp(160.0, 480.0),
    );
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        toolbarHeight: 64,
        title: searching
            ? TextField(
                controller: search,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.clear),
                    onPressed: reset,
                  ),
                ),
                onChanged: (value) {
                  timer?.cancel();
                  timer = Timer(const Duration(milliseconds: 400), () {
                    if (scroll.hasClients) scroll.jumpTo(0);
                    setState(() => query = value.trim().toLowerCase());
                  });
                },
              )
            : const FittedBox(child: Text('CHIC', style: logo)),
        actions: [
          IconButton(
            tooltip: searching ? 'Close search' : 'Search',
            onPressed: toggleSearch,
            icon: Icon(searching ? Icons.close : Icons.search),
          ),
          const SizedBox(width: 6),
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
          : RefreshIndicator(
              onRefresh: load,
              child: CustomScrollView(
                controller: scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  if (!searching && filters.contains('womens-dresses'))
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: height,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/final_project/after_hours.png',
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            ),
                            Positioned(
                              left: 20,
                              bottom: 14,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: size.width * .43,
                                  maxHeight: height - 24,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.bottomLeft,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'After\nHours',
                                        style: headline.copyWith(
                                          fontSize: 44,
                                          height: .98,
                                          color: Colors.white,
                                        ),
                                      ),
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.zero,
                                        ),
                                        onPressed: () {
                                          reset();
                                          setState(
                                            () => category = 'womens-dresses',
                                          );
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                                if (scroll.hasClients) {
                                                  scroll.animateTo(
                                                    height.clamp(
                                                      0.0,
                                                      scroll
                                                          .position
                                                          .maxScrollExtent,
                                                    ),
                                                    duration: const Duration(
                                                      milliseconds: 350,
                                                    ),
                                                    curve: Curves.easeOut,
                                                  );
                                                }
                                              });
                                        },
                                        child: const Text(
                                          'Shop dresses →',
                                          style: TextStyle(
                                            fontSize: 16,
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text('The Edit', style: headline),
                              ),
                              TextButton(
                                onPressed: reset,
                                child: const Text(
                                  'View all',
                                  style: TextStyle(
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SingleChildScrollView(
                            controller: filtersScroll,
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final key in filters)
                                  InkWell(
                                    onTap: () => setState(() => category = key),
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        minHeight: 46,
                                      ),
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 15,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            width: 2,
                                            color: key == category
                                                ? colors.primary
                                                : Colors.transparent,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        categories[key] ?? 'All',
                                        style: TextStyle(
                                          color: key == category
                                              ? colors.primary
                                              : colors.onSurface,
                                          fontWeight: key == category
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Divider(),
                        ],
                      ),
                    ),
                  ),
                  if (visible.isEmpty)
                    SliverToBoxAdapter(
                      child: StoreMessage(
                        'No matching pieces',
                        'Clear filters',
                        reset,
                        Icons.search_off,
                      ),
                    )
                  else
                    ProductGrid(visible, 'home'),
                ],
              ),
            ),
    );
  }
}
