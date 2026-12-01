import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/models/models.dart';
import '../repositories/handler_repository.dart';

class HandlerProvider extends ChangeNotifier {
  HandlerProvider(this._repository);

  final HandlerRepository _repository;

  List<Handler> _handlers = const [];
  HandlerType? _filter;
  bool _isLoading = false;
  Failure? _error;

  List<Handler> get handlers => _handlers;
  HandlerType? get filter => _filter;
  bool get isLoading => _isLoading;
  bool get isEmpty => !_isLoading && _handlers.isEmpty;
  Failure? get error => _error;

  Handler? byId(String id) {
    for (final handler in _handlers) {
      if (handler.id == id) return handler;
    }
    return null;
  }

  Future<void> load([HandlerType? type]) async {
    _filter = type;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _handlers = type == null
          ? await _repository.list()
          : await _repository.byType(type);
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
