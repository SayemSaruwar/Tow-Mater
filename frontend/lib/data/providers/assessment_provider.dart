import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/models/models.dart';
import '../repositories/assessment_repository.dart';

class AssessmentProvider extends ChangeNotifier {
  AssessmentProvider(this._repository);

  final AssessmentRepository _repository;

  List<Assessment> _assessments = const [];
  Assessment? _active;
  int _processingStep = 0;
  bool _isLoading = false;
  Failure? _error;
  StreamSubscription<int>? _processingSub;

  List<Assessment> get assessments => _assessments;
  Assessment? get active => _active;
  int get processingStep => _processingStep;
  bool get isLoading => _isLoading;
  bool get isEmpty => !_isLoading && _assessments.isEmpty;
  Failure? get error => _error;

  Assessment? byId(String id) {
    if (_active?.id == id) return _active;
    for (final item in _assessments) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _assessments = await _repository.list();
      _active ??= _assessments.isNotEmpty ? _assessments.first : null;
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> startNew(DeviceType deviceType, String pickupArea) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _active = await _repository.startNew(deviceType, pickupArea);
      _assessments = await _repository.list();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveAnswers(List<QuestionAnswer> answers) async {
    final current = _active;
    if (current == null) return;
    _error = null;
    try {
      _active = await _repository.saveAnswers(current.id, answers);
      _assessments = await _repository.list();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  Future<Assessment?> loadById(String id) async {
    if (_active?.id == id) return _active;
    try {
      final found = await _repository.getById(id);
      if (found != null) {
        _active = found;
        notifyListeners();
      }
      return found;
    } catch (_) {
      return null;
    }
  }

  Future<void> attachPhotos(int count) async {
    final current = _active;
    if (current == null) return;
    _error = null;
    try {
      _active = await _repository.attachPhotos(current.id, count);
      _assessments = await _repository.list();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  Future<void> chooseLabelMatch({
    required bool useLabelMatch,
    String? labelModelName,
    String? labelModelNumber,
  }) async {
    final current = _active;
    if (current == null) return;
    _error = null;
    try {
      _active = await _repository.chooseLabelMatch(
        current.id,
        useLabelMatch: useLabelMatch,
        labelModelName: labelModelName,
        labelModelNumber: labelModelNumber,
      );
      _assessments = await _repository.list();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  Future<void> chooseModel({
    required String modelName,
    String? modelNumber,
  }) async {
    final current = _active;
    if (current == null) return;
    _error = null;
    try {
      _active = await _repository.chooseModel(
        current.id,
        modelName: modelName,
        modelNumber: modelNumber,
      );
      _assessments = await _repository.list();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  Future<void> runAssessment() async {
    final current = _active;
    if (current == null) return;
    await _processingSub?.cancel();
    _processingStep = 0;
    _isLoading = true;
    _error = null;
    notifyListeners();

    final completer = Completer<void>();
    _processingSub = _repository.runAssessment(current.id).listen(
      (step) {
        _processingStep = step;
        notifyListeners();
      },
      onError: (Object e) {
        _error = e is Failure ? e : Failure.unknown(e.toString());
        _isLoading = false;
        notifyListeners();
        if (!completer.isCompleted) completer.complete();
      },
      cancelOnError: true,
      onDone: () async {
        try {
          _active = await _repository.getById(current.id);
          _assessments = await _repository.list();
        } on Failure catch (e) {
          _error = e;
        } catch (e) {
          _error = Failure.unknown(e.toString());
        } finally {
          _isLoading = false;
          notifyListeners();
          if (!completer.isCompleted) completer.complete();
        }
      },
    );
    return completer.future;
  }

  Future<void> chooseRoute(RouteType route) async {
    final current = _active;
    if (current == null) return;
    _error = null;
    try {
      _active = await _repository.chooseRoute(current.id, route);
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  Future<void> completeReport() async {
    final current = _active;
    if (current == null) return;
    _error = null;
    try {
      _active = await _repository.completeReport(current.id);
      _assessments = await _repository.list();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  Future<void> publish() async {
    final current = _active;
    if (current == null) return;
    _error = null;
    try {
      _active = await _repository.publish(current.id);
      _assessments = await _repository.list();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  Future<void> closeWithoutHandover(String id) async {
    _error = null;
    try {
      final updated = await _repository.closeWithoutHandover(id);
      if (_active?.id == id) {
        _active = updated;
      }
      _assessments = await _repository.list();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  Future<bool> reopenAssessment(String id) async {
    _error = null;
    try {
      final updated = await _repository.reopen(id);
      if (_active?.id == id) {
        _active = updated;
      }
      _assessments = await _repository.list();
      notifyListeners();
      return true;
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
    return false;
  }

  Future<bool> prepareRefreshValuation(String id) async {
    _error = null;
    try {
      _active = await _repository.prepareRefreshValuation(id);
      _assessments = await _repository.list();
      notifyListeners();
      return true;
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
    return false;
  }

  Future<void> markRecovered(String id, Offer offer) async {
    _error = null;
    try {
      final updated = await _repository.markRecovered(id, offer: offer);
      if (_active?.id == id) {
        _active = updated;
      }
      _assessments = await _repository.list();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  ImpactStats get impact => _repository.impactStats();

  Future<void> delete(String id) async {
    _error = null;
    try {
      await _repository.delete(id);
      if (_active?.id == id) {
        _active = null;
      }
      _assessments = await _repository.list();
    } on Failure catch (e) {
      _error = e;
    } catch (e) {
      _error = Failure.unknown(e.toString());
    }
    notifyListeners();
  }

  void reset() {
    _processingSub?.cancel();
    _repository.reset();
    _active = null;
    _processingStep = 0;
    _error = null;
    load();
  }

  @override
  void dispose() {
    _processingSub?.cancel();
    super.dispose();
  }
}
