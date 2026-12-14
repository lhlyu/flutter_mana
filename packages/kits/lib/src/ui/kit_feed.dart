import 'package:flutter/widgets.dart';

import '../data/bounded_collector.dart';
import 'kit_ui.dart';

class KitFeed<T> extends StatefulWidget {
  const KitFeed({
    super.key,
    required this.collector,
    required this.categories,
    required this.categoryOf,
    required this.searchText,
    required this.itemBuilder,
  });
  final BoundedCollector<T> collector;
  final List<String> categories;
  final String Function(T) categoryOf;
  final String Function(T) searchText;
  final Widget Function(BuildContext, T) itemBuilder;
  @override
  State<KitFeed<T>> createState() => _KitFeedState<T>();
}

class _KitFeedState<T> extends State<KitFeed<T>> {
  final _query = TextEditingController();
  final _scroll = ScrollController();
  String? _category;
  bool _filter = false;
  bool _locked = false;
  bool _updateScheduled = false;
  bool _scrollScheduled = false;
  bool _pendingScroll = false;
  int? _observedTotal;
  bool _active = true;
  final _filteredSeqs = <int>[];
  final _filteredItems = <T>[];
  int _lastResetCount = -1;
  int _lastTotalAdded = -1;
  String _filteredQuery = '';
  String? _filteredCategory;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wasActive = _active;
    _active = TickerMode.valuesOf(context).enabled;
    if (!wasActive && _active && _pendingScroll) {
      _pendingScroll = false;
      _changed();
    }
  }

  @override
  void initState() {
    super.initState();
    widget.collector.addListener(_changed);
  }

  @override
  void didUpdateWidget(KitFeed<T> old) {
    super.didUpdateWidget(old);
    if (old.collector != widget.collector) {
      _observedTotal = null;
      old.collector.removeListener(_changed);
      widget.collector.addListener(_changed);
    }
    if (old.collector != widget.collector ||
        old.categoryOf != widget.categoryOf ||
        old.searchText != widget.searchText) {
      _invalidateFilter();
    }
  }

  void _invalidateFilter() {
    _filteredSeqs.clear();
    _filteredItems.clear();
    _lastResetCount = -1;
    _lastTotalAdded = -1;
  }

  bool _matchesFilter(T item, String query) =>
      (_category == null || widget.categoryOf(item) == _category) &&
      (query.isEmpty || widget.searchText(item).toLowerCase().contains(query));

  List<T> _filterItems(String query) {
    if (_filteredQuery != query || _filteredCategory != _category) {
      _invalidateFilter();
      _filteredQuery = query;
      _filteredCategory = _category;
    }
    final collector = widget.collector;
    final data = collector.data;
    if (_category == null && query.isEmpty) return data;

    final resetCount = collector.resetCount;
    final totalAdded = collector.totalAdded;
    final headSeq = collector.headSequence;

    if (resetCount != _lastResetCount ||
        _lastTotalAdded < 0 ||
        totalAdded < _lastTotalAdded) {
      _filteredSeqs.clear();
      _filteredItems.clear();
      for (var i = 0; i < data.length; i++) {
        final item = data[i];
        if (_matchesFilter(item, query)) {
          _filteredSeqs.add(headSeq + i);
          _filteredItems.add(item);
        }
      }
      _lastResetCount = resetCount;
      _lastTotalAdded = totalAdded;
      return _filteredItems;
    }

    if (totalAdded == _lastTotalAdded) return _filteredItems;

    // Drop evicted entries from the head in O(dropped).
    var drop = 0;
    while (drop < _filteredSeqs.length && _filteredSeqs[drop] < headSeq) {
      drop++;
    }
    if (drop > 0) {
      _filteredSeqs.removeRange(0, drop);
      _filteredItems.removeRange(0, drop);
    }

    // Evaluate only entries added since the previous filter pass.
    final startSeq = _lastTotalAdded > headSeq ? _lastTotalAdded : headSeq;
    final startIndex = startSeq - headSeq;
    for (var i = startIndex; i < data.length; i++) {
      final item = data[i];
      if (_matchesFilter(item, query)) {
        _filteredSeqs.add(headSeq + i);
        _filteredItems.add(item);
      }
    }
    _lastTotalAdded = totalAdded;
    return _filteredItems;
  }

  void _changed() {
    if (!mounted) return;
    if (!_active) {
      _pendingScroll = true;
      return;
    }
    if (_updateScheduled) return;
    _updateScheduled = true;
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) {
      _updateScheduled = false;
      if (!mounted) return;
      if (!_active) {
        _pendingScroll = true;
        return;
      }
      setState(() {});
    });
    binding.ensureVisualUpdate();
  }

  void _scheduleScrollToBottom([int retries = 2]) {
    if (_scrollScheduled) return;
    _scrollScheduled = true;
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) {
      _scrollScheduled = false;
      if (!mounted ||
          !_active ||
          _locked ||
          !_scroll.hasClients ||
          _scroll.position.isScrollingNotifier.value) {
        return;
      }
      final max = _scroll.position.maxScrollExtent;
      if (_scroll.position.pixels != max) {
        _scroll.jumpTo(max);
        if (retries > 1) _scheduleScrollToBottom(retries - 1);
      }
    });
    binding.ensureVisualUpdate();
  }

  @override
  void dispose() {
    widget.collector.removeListener(_changed);
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _filter ? _query.text.trim().toLowerCase() : '';
    final items = _filterItems(query);
    final filtering = _category != null || query.isNotEmpty;
    if (_active) {
      // Ignore incoming records excluded by the current filters, even when
      // the collector evicts an older match and the result count changes.
      final previous = _observedTotal;
      final total = widget.collector.totalAdded;
      _observedTotal = total;
      final lastMatch = filtering ? _filteredSeqs.lastOrNull : total - 1;
      if (!_locked &&
          previous != null &&
          lastMatch != null &&
          lastMatch >= previous) {
        _scheduleScrollToBottom();
      }
    }
    return KitScaffold(
      header: Column(
        mainAxisSize: .min,
        children: [
          KitTabs<String?>(
            values: [null, ...widget.categories],
            value: _category,
            label: (value) => value ?? kitText(context, 'common.all'),
            onChanged: (value) => setState(() => _category = value),
          ),
          if (_filter)
            KitField.search(
              controller: _query,
              onChanged: (_) => setState(() {}),
            ),
          const KitDivider(),
        ],
      ),
      body: items.isEmpty
          ? KitMessage(
              kitText(
                context,
                widget.collector.length == 0
                    ? 'common.empty'
                    : 'common.no_matches',
              ),
              action: filtering
                  ? KitButton(
                      label: kitText(context, 'common.reset_filters'),
                      onPressed: () => setState(() {
                        _query.clear();
                        _category = null;
                      }),
                    )
                  : null,
            )
          : ListView.separated(
              controller: _scroll,
              primary: false,
              physics: const ClampingScrollPhysics(),
              itemCount: items.length,
              padding: const .only(bottom: 8),
              itemBuilder: (context, index) =>
                  widget.itemBuilder(context, items[index]),
              separatorBuilder: (_, _) => const KitDivider(),
            ),
      footer: KitToolbar(
        children: [
          KitButton(
            label: kitText(context, 'common.clear'),
            icon: .clear,
            iconOnly: true,
            onPressed: widget.collector.length == 0
                ? null
                : widget.collector.clear,
          ),
          KitButton(
            label: kitText(context, 'common.top'),
            icon: .top,
            iconOnly: true,
            onPressed: items.isEmpty
                ? null
                : () {
                    if (_scroll.hasClients) _scroll.jumpTo(0);
                  },
          ),
          KitButton(
            label: kitText(context, 'common.bottom'),
            icon: .bottom,
            iconOnly: true,
            onPressed: items.isEmpty
                ? null
                : () {
                    if (_scroll.hasClients) {
                      _scroll.jumpTo(_scroll.position.maxScrollExtent);
                    }
                  },
          ),
          KitButton(
            label: kitText(context, _locked ? 'common.unlock' : 'common.lock'),
            icon: _locked ? .lock : .unlock,
            iconOnly: true,
            selected: _locked,
            onPressed: () => setState(() => _locked = !_locked),
          ),
          KitButton(
            label: kitText(context, 'common.search'),
            icon: .search,
            iconOnly: true,
            selected: _filter,
            onPressed: () => setState(() => _filter = !_filter),
          ),
        ],
      ),
    );
  }
}
