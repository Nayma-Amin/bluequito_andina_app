import 'dart:convert';

import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/core/services/session_store.dart';
import 'package:bluequito_andina_app/features/home/model/banner_color.dart';
import 'package:bluequito_andina_app/features/home/presentation/providers/home_provider.dart';
import 'package:bluequito_andina_app/features/products/data/product_repository.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';
import 'package:bluequito_andina_app/features/products/model/product_filter.dart';
import 'package:bluequito_andina_app/features/products/presentation/providers/products_provider.dart';
import 'package:bluequito_andina_app/features/profile/model/legal_document.dart';
import 'package:bluequito_andina_app/features/settings/presentation/open_whatsapp.dart';
import 'package:bluequito_andina_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _product(
  int number, {
  double? offerPrice,
  int discount = 0,
}) => {
  'id': '$number',
  'name': 'Producto $number',
  'code': '',
  'presentation': '60 cápsulas',
  'category': {'id': 'c1', 'name': 'Vitaminas'},
  'price': 35,
  'offerPrice': offerPrice,
  'discount': discount,
  'stock': 4,
  'images': <String>[],
  'description': '',
  'usage': '',
  'ingredients': '',
  'featured': true,
};

http.Response _answer(int status, Map<String, dynamic> body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response _ok(Object? data, {int? total}) => _answer(200, {
  'success': true,
  'data': data,
  if (total != null) 'meta': {'total': total},
});

void main() {
  ProviderContainer appWith(MockClientHandler answer) {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        networkCallerProvider.overrideWithValue(
          NetworkCaller(client: MockClient(answer), session: SessionStore()),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('an offer becomes the price, and the normal one the old price', () {
    final normal = Product.fromJson(_product(1));
    expect(normal.price, 35);
    expect(normal.isOnOffer, isFalse);
    expect(normal.code, isNull);
    expect(normal.image, isNull);

    final offer = Product.fromJson(_product(1, offerPrice: 28, discount: 20));
    expect(offer.price, 28);
    expect(offer.oldPrice, 35);
    expect(offer.isOnOffer, isTrue);
    expect(offer.discount, 20);
  });

  test('each line of the benefits is one benefit', () {
    expect(Product.fromJson(_product(1)).benefits, isEmpty);
    final product = Product.fromJson({
      ..._product(1),
      'benefits': '- Sin azúcar\n\n  Fácil de tomar \n• Con B-12',
      'usage': 'Dos al día.',
    });
    expect(product.benefits, ['Sin azúcar', 'Fácil de tomar', 'Con B-12']);
    expect(product.usage, 'Dos al día.');
  });

  test('sends the search and all the filters to the API', () async {
    late Uri sent;
    final app = appWith((request) async {
      sent = request.url;
      return _ok([], total: 0);
    });
    await app
        .read(productRepositoryProvider)
        .search(
          const ProductFilter(
            search: 'té verde',
            categoryId: 'c1',
            upTo30: true,
            availableOnly: true,
            offersOnly: true,
          ),
          page: 2,
        );
    expect(sent.path, '/api/v1/products');
    expect(sent.queryParameters, {
      'channel': 'app',
      'search': 'té verde',
      'category': 'c1',
      'maxPrice': '30',
      'available': 'true',
      'onOffer': 'true',
      'page': '2',
    });
  });

  test('loads the next page once, without repeating products', () async {
    final pages = <String?>[];
    final app = appWith((request) async {
      final page = request.url.queryParameters['page'];
      pages.add(page);
      return page == '1'
          ? _ok([for (var i = 1; i <= 20; i++) _product(i)], total: 22)
          : _ok([for (var i = 20; i <= 22; i++) _product(i)], total: 22);
    });
    final provider = productListProvider(const ProductFilter());
    final list = app.listen(provider, (_, _) {});
    expect(list.read().isLoading, isTrue);
    await pumpEventQueue();
    expect(list.read().products.length, 20);
    expect(list.read().total, 22);

    final notifier = app.read(provider.notifier);
    await Future.wait([notifier.loadMore(), notifier.loadMore()]);
    await notifier.loadMore();
    expect(pages, ['1', '2']);
    expect(list.read().products.length, 22);
    expect(list.read().hasMore, isFalse);
  });

  test('keeps the products when the next page fails', () async {
    var isOffline = false;
    final app = appWith((_) async {
      if (isOffline) throw http.ClientException('off');
      return _ok([_product(1)], total: 2);
    });
    final provider = productListProvider(const ProductFilter());
    final list = app.listen(provider, (_, _) {});
    await pumpEventQueue();
    isOffline = true;
    await app.read(provider.notifier).loadMore();
    expect(list.read().products.length, 1);
    expect(list.read().error, isA<ApiException>());
  });

  test('loads the products on the screen again, with all its pages', () async {
    var products = [for (var i = 1; i <= 22; i++) i];
    var isOffline = false;
    final app = appWith((request) async {
      if (isOffline) throw http.ClientException('off');
      final page = int.parse(request.url.queryParameters['page']!);
      return _ok([
        for (final i in products.skip((page - 1) * 20).take(20)) _product(i),
      ], total: products.length);
    });
    final provider = productListProvider(const ProductFilter());
    final list = app.listen(provider, (_, _) {});
    List<String> ids() => [
      for (final product in list.read().products) product.id,
    ];
    await pumpEventQueue();
    final notifier = app.read(provider.notifier);
    await notifier.loadMore();
    expect(ids(), hasLength(22));

    // One was deleted in the panel, and one is new
    products = [30, for (var i = 2; i <= 22; i++) i];
    await notifier.refresh();
    expect(ids(), ['30', for (var i = 2; i <= 22; i++) '$i']);
    expect(list.read().hasMore, isFalse);

    isOffline = true;
    await expectLater(notifier.refresh(), throwsA(isA<ApiException>()));
    expect(ids(), hasLength(22));
    expect(list.read().error, isNull);

    // Only one page is left, and it can grow again
    isOffline = false;
    products = [2, 3];
    await notifier.refresh();
    expect(ids(), ['2', '3']);
    products = [for (var i = 1; i <= 25; i++) i];
    final refreshing = notifier.refresh();
    await notifier.loadMore();
    await refreshing;
    await pumpEventQueue();
    expect(ids(), [for (var i = 1; i <= 25; i++) '$i']);
  });

  test('a category without products in the app is hidden', () async {
    final app = appWith(
      (_) async => _ok([
        {'id': 'c1', 'name': 'Aceites', 'productCount': 0, 'image': null},
        {'id': 'c2', 'name': 'Vitaminas', 'productCount': 2, 'image': null},
      ]),
    );
    final categories = await app.read(categoriesProvider.future);
    expect(categories.map((c) => c.name), ['Vitaminas']);
  });

  test('Home has the banners in order, with their color', () async {
    Map<String, dynamic> banner(int product, String color) => {
      'id': 'b$product',
      'title': 'Banner $product',
      'subtitle': '',
      'color': color,
      'product': _product(product),
    };
    var banners = [banner(7, 'pink'), banner(3, 'a new one')];
    final app = appWith(
      (_) async => _ok({
        'banners': banners,
        'featured': [_product(1)],
      }),
    );
    final first = await app.read(homeProvider.future);
    expect(first.banners.map((b) => b.product.id), ['7', '3']);
    expect(first.banners.map((b) => b.color), [
      BannerColor.pink,
      BannerColor.blue,
    ]);
    expect(first.featured.single.name, 'Producto 1');

    banners = [];
    app.invalidate(homeProvider);
    expect((await app.read(homeProvider.future)).banners, isEmpty);
  });

  test('a hidden product answers NOT_FOUND', () async {
    final app = appWith(
      (_) async => _answer(404, {'success': false, 'code': 'NOT_FOUND'}),
    );
    await expectLater(
      app.read(productRepositoryProvider).get('1'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NOT_FOUND')),
    );
  });

  test('the WhatsApp message is already written', () {
    final link = whatsAppLink('+593 99 000 0000', 'Hola, ¿tienen té & miel?');
    expect(link?.scheme, 'whatsapp');
    expect(link?.queryParameters, {
      'phone': '593990000000',
      'text': 'Hola, ¿tienen té & miel?',
    });
    expect('$link', isNot(contains('+')));
    expect(whatsAppLink('', 'Hola'), isNull);
  });

  test('the legal texts come from the settings, with their headings', () async {
    final app = appWith(
      (_) async => _ok({
        'deliveryCost': 3.5,
        'whatsapp': '',
        'terms': 'Introducción.\n\n1. Pagos\nTexto de los pagos.',
        'privacy': '',
      }),
    );
    final settings = await app.read(settingsProvider.future);
    expect(settings.deliveryCost, 3.5);
    expect(legalLines(LegalDocument.terms.textIn(settings)), [
      (text: 'Introducción.', isHeading: false),
      (text: '1. Pagos', isHeading: true),
      (text: 'Texto de los pagos.', isHeading: false),
    ]);
    expect(legalLines(LegalDocument.privacy.textIn(settings)), isEmpty);
  });
}
