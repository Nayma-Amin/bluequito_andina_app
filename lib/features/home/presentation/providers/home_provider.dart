import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/features/home/data/home_repository.dart';
import 'package:bluequito_andina_app/features/home/model/home_content.dart';

final homeProvider = FutureProvider<HomeContent>(
  (ref) => ref.watch(homeRepositoryProvider).get(),
);
