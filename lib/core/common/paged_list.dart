import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:bluequito_andina_app/core/common/async_content.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/core/common/pull_to_refresh.dart';

/// One page of a list of the API. [total] counts the items of all pages.
typedef ListPage<T> = ({List<T> items, int total});

/// A list of the API, loaded page by page.
class PagedNotifier<T> extends StateNotifier<AsyncValue<List<T>>> {
  PagedNotifier({required this.loadPage, required this.idOf})
    : super(const AsyncLoading()) {
    refresh();
  }

  /// How many items the API sends on each page.
  static const pageSize = 20;

  final Future<ListPage<T>> Function(int page) loadPage;

  /// What makes each item different, so none appears twice.
  final Object Function(T item) idOf;

  /// The last request. An answer to an earlier one is ignored.
  int _request = 0;
  bool _hasMore = false;
  bool _isLoadingMore = false;

  /// Loads the newest, with as many pages as there are on the screen, so they
  /// stay where they were. When it fails, the earlier ones stay.
  Future<void> refresh() async {
    final request = ++_request;
    _isLoadingMore = false;
    try {
      final shown = (state.value?.length ?? 0) / pageSize;
      final pages = await Future.wait([
        for (var page = 1; page <= math.max(1, shown.ceil()); page++)
          loadPage(page),
      ]);
      if (!mounted || request != _request) return;
      final items = {
        for (final page in pages)
          for (final item in page.items) idOf(item): item,
      };
      _hasMore = items.length < pages.first.total;
      state = AsyncData([...items.values]);
    } catch (error, stack) {
      if (!mounted || request != _request || state.hasValue) return;
      state = AsyncError(error, stack);
    }
  }

  void retry() {
    state = const AsyncLoading();
    refresh();
  }

  Future<void> loadMore() async {
    final before = state.value;
    if (before == null || !_hasMore || _isLoadingMore) return;
    _isLoadingMore = true;
    final request = _request;
    try {
      final page = await loadPage(before.length ~/ pageSize + 1);
      if (!mounted || request != _request) return;
      // A new one meanwhile moves the others one place
      final known = before.map(idOf).toSet();
      final items = [
        ...before,
        for (final item in page.items)
          if (!known.contains(idOf(item))) item,
      ];
      _hasMore = items.length > before.length && items.length < page.total;
      state = AsyncData(items);
    } catch (_) {
      // Pulling down loads them again
      if (request == _request) _hasMore = false;
    } finally {
      if (request == _request) _isLoadingMore = false;
    }
  }

  /// Puts the newest details of one item in the list.
  void update(T item) {
    final items = state.value;
    if (items == null) return;
    state = AsyncData([
      for (final other in items)
        if (idOf(other) == idOf(item)) item else other,
    ]);
  }
}

/// Shows what [notifier] loaded. Pulling down asks for the newest, and the
/// next page comes before the end is reached.
class PagedList<T> extends StatelessWidget {
  const PagedList({
    super.key,
    required this.state,
    required this.notifier,
    required this.padding,
    required this.loadingHeight,
    required this.empty,
    required this.itemBuilder,
  });

  final AsyncValue<List<T>> state;
  final PagedNotifier<T> notifier;
  final EdgeInsets padding;

  /// Height of each gray shape while it loads.
  final double loadingHeight;
  final Widget empty;
  final Widget Function(T item) itemBuilder;

  static const _loadBefore = 600.0;

  @override
  Widget build(BuildContext context) {
    return AsyncContent(
      state: state,
      onRetry: notifier.retry,
      loading: ListView(
        padding: padding,
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LoadingShape(height: loadingHeight),
            ),
        ],
      ),
      builder: (items) => items.isEmpty
          ? PullToRefresh.filled(onRefresh: notifier.refresh, child: empty)
          : PullToRefresh(
              onRefresh: notifier.refresh,
              child: NotificationListener<ScrollNotification>(
                onNotification: (scroll) {
                  if (scroll.metrics.extentAfter < _loadBefore) {
                    notifier.loadMore();
                  }
                  return false;
                },
                child: ListView.builder(
                  physics: PullToRefresh.physics,
                  padding: padding,
                  itemCount: items.length,
                  itemBuilder: (_, i) => itemBuilder(items[i]),
                ),
              ),
            ),
    );
  }
}
