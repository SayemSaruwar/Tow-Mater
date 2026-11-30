import '../../core/models/models.dart';
import '../seed/seed_data.dart';

abstract class HandlerRepository {
  Future<List<Handler>> list();
  Future<List<Handler>> byType(HandlerType type);
  Future<Handler?> getById(String id);
}

class MockHandlerRepository implements HandlerRepository {
  @override
  Future<List<Handler>> list() async => List.unmodifiable(SeedData.handlers);

  @override
  Future<List<Handler>> byType(HandlerType type) async =>
      List.unmodifiable(SeedData.handlers.where((h) => h.type == type));

  @override
  Future<Handler?> getById(String id) async {
    for (final handler in SeedData.handlers) {
      if (handler.id == id) return handler;
    }
    return null;
  }
}
