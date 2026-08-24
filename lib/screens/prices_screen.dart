import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/price_record.dart';
import '../services/price_service.dart';
import '../widgets/skeleton.dart';

class PricesScreen extends StatefulWidget {
  const PricesScreen({super.key});

  @override
  State<PricesScreen> createState() => _PricesScreenState();
}

class _PricesScreenState extends State<PricesScreen> {
  final PriceService _service = PriceService.instance;

  List<PriceRecord> _prices = [];
  bool _loading = true;
  bool _refreshing = false;
  String? _error;
  String _search = '';
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _loadPrices();
  }

  Future<void> _loadPrices({bool manual = false}) async {
    if (manual) {
      setState(() => _refreshing = true);
    } else if (_prices.isEmpty) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final cached = _prices.isEmpty
          ? await _service.getCachedPrices()
          : <PriceRecord>[];

      if (cached.isNotEmpty && mounted) {
        setState(() {
          _prices = cached;
          _loading = false;
          _error = null;
        });
      }

      final fresh = await _service.getPrices();

      if (!mounted) return;

      setState(() {
        _prices = fresh;
        _loading = false;
        _refreshing = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _refreshing = false;
        if (_prices.isEmpty) {
          _error = e.toString().replaceFirst('Exception: ', '');
        }
      });
    }
  }

  List<PriceRecord> get _filteredPrices {
    final query = _search.trim().toLowerCase();

    return _prices.where((price) {
      final matchesSearch =
          query.isEmpty ||
          price.spice.toLowerCase().contains(query) ||
          (price.market?.toLowerCase().contains(query) ?? false) ||
          price.priceType.toLowerCase().contains(query);

      final matchesFilter =
          _filter == 'All' ||
          price.priceType.toUpperCase() == _filter.toUpperCase();

      return matchesSearch && matchesFilter;
    }).toList();
  }

  double get _highestPrice {
    if (_prices.isEmpty) return 0;
    return _prices.map((e) => e.avgPrice).reduce((a, b) => a > b ? a : b);
  }

  // double get _lowestPrice {
  //   if (_prices.isEmpty) return 0;
  //   return _prices.map((e) => e.avgPrice).reduce((a, b) => a < b ? a : b);
  // }
  double get _lowestPrice {
    final validPrices = _prices
        .map((e) => e.avgPrice)
        .where((price) => price > 0)
        .toList();

    if (validPrices.isEmpty) return 0;

    return validPrices.reduce((a, b) => a < b ? a : b);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: () => _loadPrices(manual: true),
        child: _buildResponsiveBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      titleSpacing: 24,
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.eco_rounded),
          SizedBox(width: 10),
          Text('Spice Market', style: TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
      actions: [
        if (_refreshing)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else
          IconButton(
            tooltip: 'Refresh market prices',
            onPressed: () => _loadPrices(manual: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildResponsiveBody() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth >= 1200
            ? 1100.0
            : constraints.maxWidth >= 800
            ? 900.0
            : double.infinity;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth >= 700 ? 28 : 16,
                vertical: 20,
              ),
              children: [
                _buildHero(),
                const SizedBox(height: 18),
                if (_loading && _prices.isEmpty) ...[
                  const SummarySkeleton(),
                  const SizedBox(height: 18),
                  _buildSearch(),
                  const SizedBox(height: 12),
                  _buildFilters(),
                  const SizedBox(height: 18),
                  const PriceListSkeleton(),
                ] else if (_error != null && _prices.isEmpty)
                  _buildError()
                else ...[
                  _buildSummary(),
                  const SizedBox(height: 18),
                  _buildSearch(),
                  const SizedBox(height: 12),
                  _buildFilters(),
                  const SizedBox(height: 18),
                  if (_refreshing)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  _buildResults(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHero() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.secondaryContainer,
          ],
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live Spice Market',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 8),
          Text(
            'Latest auction and market prices in one place.',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;

          final items = [
            _SummaryItem(
              icon: Icons.inventory_2_outlined,
              label: 'Records',
              value: '${_prices.length}',
            ),
            _SummaryItem(
              icon: Icons.trending_up,
              label: 'Highest',
              value: '₹${_highestPrice.toStringAsFixed(2)}',
            ),
            _SummaryItem(
              icon: Icons.trending_down,
              label: 'Lowest',
              value: '₹${_lowestPrice.toStringAsFixed(2)}',
            ),
          ];

          return compact
              ? Column(children: items)
              : Row(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      Expanded(child: items[i]),
                      if (i != items.length - 1) const SizedBox(width: 12),
                    ],
                  ],
                );
        },
      ),
    );
  }

  Widget _buildSearch() {
    return TextField(
      onChanged: (value) => setState(() => _search = value),
      decoration: InputDecoration(
        hintText: 'Search spices, markets or price type',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _search.isNotEmpty
            ? IconButton(
                onPressed: () => setState(() => _search = ''),
                icon: const Icon(Icons.clear),
              )
            : null,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final filter in ['All', 'Auction', 'Market'])
          ChoiceChip(
            label: Text(filter),
            selected: _filter == filter,
            onSelected: (_) => setState(() => _filter = filter),
          ),
      ],
    );
  }

  Widget _buildResults() {
    final prices = _filteredPrices;

    if (prices.isEmpty) return _buildEmptyState();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text(
            'Market Prices',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
          ),
        ),
        for (final price in prices)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PriceCard(price: price),
          ),
      ],
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 80),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 64),
          const SizedBox(height: 16),
          const Text(
            'Unable to load market prices',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(_error ?? 'Please try again.', textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _loadPrices(manual: true),
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 70),
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 55),
          const SizedBox(height: 12),
          const Text(
            'No prices found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Try another spice, market or filter.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Icon(icon, size: 24),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  final PriceRecord price;

  const _PriceCard({required this.price});

  @override
  Widget build(BuildContext context) {
    final isAuction = price.priceType.toUpperCase() == 'AUCTION';
    final date = DateFormat('dd/MM/yyyy').format(price.priceDate);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 520;

            final header = compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        price.spice,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '₹${price.avgPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Text(
                          price.spice,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '₹${price.avgPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isAuction
                        ? Colors.green.withValues(alpha: 0.12)
                        : Colors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    price.priceType.toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: isAuction
                          ? Colors.green.shade700
                          : Colors.orange.shade800,
                    ),
                  ),
                ),
                if (price.market != null) ...[
                  const SizedBox(height: 10),
                  Text('Market: ${price.market}'),
                ],
                if (price.grade != null) ...[
                  const SizedBox(height: 5),
                  Text('Grade: ${price.grade}'),
                ],
                const SizedBox(height: 8),
                Text('Date: $date'),
                if (price.minPrice != null || price.maxPrice != null) ...[
                  const SizedBox(height: 7),
                  Text(_rangeText(price)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  String _rangeText(PriceRecord price) {
    final min = price.minPrice;
    final max = price.maxPrice;

    if (min != null && max != null) {
      if (min == max) return 'Range: ₹${min.toStringAsFixed(2)}';
      return 'Range: ₹${min.toStringAsFixed(2)} – ₹${max.toStringAsFixed(2)}';
    }

    if (min != null) return 'Range: ₹${min.toStringAsFixed(2)}';
    if (max != null) return 'Range: ₹${max.toStringAsFixed(2)}';

    return '';
  }
}
