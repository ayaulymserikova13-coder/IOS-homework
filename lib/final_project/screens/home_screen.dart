import 'dart:async';

import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import '../widgets/product_photo.dart';

enum SortOrder {
  recommended('Recommended'),
  low('Price: Low to High'),
  high('Price: High to Low'),
  rating('Highest Rated');

  final String label;
  const SortOrder(this.label);
}

class HomeScreen extends StatefulWidget {
  final ApiService api;
  const HomeScreen(this.api, {super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  SortOrder order = SortOrder.recommended;
  Future<void> chooseSort() async {
    final choice = await showModalBottomSheet<SortOrder>(
      context: context,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text('Sort', style: headline),
              ),
              for (final item in SortOrder.values)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 22),
                  selected: item == order,
                  title: Text(item.label),
                  trailing: item == order ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, item),
                ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
    if (mounted && choice != null) setState(() => order = choice);
  }

  final scroll = ScrollController();
  final filtersScroll = ScrollController();
  bool searching = false;
  bool scrolled = false;
  final search = TextEditingController();
  Timer? timer;
  String query = '';
  String? category, error;
  List<Product>? products;
  @override
  void initState() {
    super.initState();
    scroll.addListener(() {
      final moved = scroll.offset > 0;
      if (scrolled != moved) setState(() => scrolled = moved);
    });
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
    // where().toList() keeps the API order intact for Recommended.
    switch (order) {
      case SortOrder.recommended:
        break;
      case SortOrder.low:
        visible.sort((a, b) => a.price.compareTo(b.price));
      case SortOrder.high:
        visible.sort((a, b) => b.price.compareTo(a.price));
      case SortOrder.rating:
        visible.sort((a, b) => (b.rating ?? -1).compareTo(a.rating ?? -1));
    }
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
        toolbarHeight: 62,
        shape: Border(
          bottom: BorderSide(
            color: scrolled ? colors.outlineVariant : Colors.transparent,
          ),
        ),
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
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 180),
                                  layoutBuilder: (current, previous) => Stack(
                                    alignment: Alignment.centerLeft,
                                    children: [...previous, ?current],
                                  ),
                                  child: Text(
                                    categories[category] ?? 'The Edit',
                                    key: ValueKey(category),
                                    style: headline.copyWith(
                                      fontSize: size.width < 360 ? 30 : 33,
                                    ),
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: chooseSort,
                                style: TextButton.styleFrom(
                                  foregroundColor:
                                      order == SortOrder.recommended
                                      ? colors.onSurface
                                      : colors.primary,
                                ),
                                icon: const Icon(Icons.tune, size: 19),
                                label: const Text(
                                  'Sort',
                                  style: TextStyle(fontSize: 15),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          SingleChildScrollView(
                            controller: filtersScroll,
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final key in filters)
                                  Builder(
                                    builder: (tabContext) {
                                      final active = key == category;
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          right: 24,
                                        ),
                                        child: InkWell(
                                          onTap: () {
                                            setState(() => category = key);
                                            Scrollable.of(
                                              tabContext,
                                            ).position.ensureVisible(
                                              tabContext.findRenderObject()!,
                                              alignment: .5,
                                              duration: const Duration(
                                                milliseconds: 220,
                                              ),
                                              curve: Curves.easeOut,
                                            );
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            alignment: Alignment.center,
                                            constraints: const BoxConstraints(
                                              minHeight: 46,
                                              minWidth: 46,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              border: Border(
                                                bottom: BorderSide(
                                                  width: 2,
                                                  color: active
                                                      ? colors.primary
                                                      : Colors.transparent,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              categories[key] ?? 'All',
                                              style: TextStyle(
                                                fontSize: 15,
                                                color: active
                                                    ? colors.primary
                                                    : colors.onSurface,
                                                fontWeight: active
                                                    ? FontWeight.w600
                                                    : FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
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
