import 'dart:async';

import 'package:flutter/material.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/home/model/home_content.dart';
import 'package:bluequito_andina_app/features/home/presentation/widgets/offer_banner.dart';

/// The banners, one after another in the order of the panel. After the last one
/// comes the first.
class BannerCarousel extends StatefulWidget {
  const BannerCarousel({super.key, required this.banners, required this.onTap});

  final List<HomeBanner> banners;
  final ValueChanged<HomeBanner> onTap;

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  /// Same time as the panel's preview.
  static const _timeForEach = Duration(seconds: 5);

  // The pages have no end. This one shows the first banner, and is far from
  // the start so the customer can also swipe back.
  late int _page = widget.banners.length * 1000;
  late final _pages = PageController(initialPage: _page);
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(BannerCarousel old) {
    super.didUpdateWidget(old);
    if (old.banners.length != widget.banners.length) _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    // It would interrupt a screen reader, or someone who turned motion off
    final isStill =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    if (isStill || widget.banners.length < 2) return;
    _timer = Timer.periodic(_timeForEach, (_) {
      if (!_pages.hasClients) return;
      _pages.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  Widget _banner(int index) {
    final banner = widget.banners[index];
    return OfferBanner(banner: banner, onTap: () => widget.onTap(banner));
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.banners.length;
    if (count == 1) return _banner(0);

    return Column(
      children: [
        SizedBox(
          height: OfferBanner.height,
          // It waits while the customer touches it
          child: Listener(
            onPointerDown: (_) => _timer?.cancel(),
            onPointerUp: (_) => _start(),
            onPointerCancel: (_) => _start(),
            child: PageView.builder(
              controller: _pages,
              // Has the next photo ready
              allowImplicitScrolling: true,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (_, page) => _banner(page % count),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _Dots(count: count, current: _page % count),
      ],
    );
  }
}

/// Shows which banner is open.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: i == current ? 20 : 7,
            height: 7,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: i == current ? AppTheme.navy : AppTheme.outline,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
