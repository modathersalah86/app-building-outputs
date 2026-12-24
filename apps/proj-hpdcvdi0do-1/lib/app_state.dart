import 'package:flutter/widgets.dart';

import 'content.dart';

class AppState extends ChangeNotifier {
  final Set<String> _favoritePhraseIds = <String>{};
  final Set<String> _learnedPhraseIds = <String>{};
  final Set<String> _readGuideIds = <String>{};
  final Set<String> _appliedActions = <String>{};
  final Map<String, int> _scenarioAnswers = <String, int>{};

  String _phraseCategory = 'all';
  bool _favoritesOnly = false;
  int _dailyOffset = 0;

  String get phraseCategory => _phraseCategory;
  bool get favoritesOnly => _favoritesOnly;

  int get favoriteCount => _favoritePhraseIds.length;
  int get learnedCount => _learnedPhraseIds.length;
  int get readGuideCount => _readGuideIds.length;
  int get answeredScenarioCount => _scenarioAnswers.length;

  int get correctScenarioCount {
    var count = 0;
    for (final scenario in scenarios) {
      final answer = _scenarioAnswers[scenario.id];
      if (answer != null &&
          answer == scenario.options.indexWhere((option) => option.isBest)) {
        count++;
      }
    }
    return count;
  }

  int get journeyTotal => phrases.length + guides.length + scenarios.length;
  int get journeyDone =>
      _learnedPhraseIds.length + _readGuideIds.length + correctScenarioCount;
  double get journeyProgress =>
      journeyTotal == 0 ? 0 : journeyDone / journeyTotal;

  HumblePhrase get dailyPhrase {
    final now = DateTime.now();
    final seed = now.year + now.month * 31 + now.day;
    return phrases[(seed + _dailyOffset) % phrases.length];
  }

  List<HumblePhrase> get visiblePhrases {
    return phrases.where((phrase) {
      if (_favoritesOnly && !_favoritePhraseIds.contains(phrase.id)) {
        return false;
      }
      if (_phraseCategory != 'all' && phrase.categoryId != _phraseCategory) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  bool isFavorite(String phraseId) => _favoritePhraseIds.contains(phraseId);
  bool isLearned(String phraseId) => _learnedPhraseIds.contains(phraseId);
  bool isGuideRead(String guideId) => _readGuideIds.contains(guideId);
  bool isActionDone(String guideId, int index) =>
      _appliedActions.contains('$guideId:$index');

  int actionCountFor(String guideId) {
    return _appliedActions.where((key) => key.startsWith('$guideId:')).length;
  }

  int? scenarioAnswer(String scenarioId) => _scenarioAnswers[scenarioId];

  void toggleFavorite(String phraseId) {
    if (!_favoritePhraseIds.add(phraseId)) {
      _favoritePhraseIds.remove(phraseId);
    }
    notifyListeners();
  }

  void toggleLearned(String phraseId) {
    if (!_learnedPhraseIds.add(phraseId)) {
      _learnedPhraseIds.remove(phraseId);
    }
    notifyListeners();
  }

  void toggleGuideRead(String guideId) {
    if (!_readGuideIds.add(guideId)) {
      _readGuideIds.remove(guideId);
    }
    notifyListeners();
  }

  void toggleAction(String guideId, int index) {
    final key = '$guideId:$index';
    if (!_appliedActions.add(key)) {
      _appliedActions.remove(key);
    }
    notifyListeners();
  }

  void answerScenario(String scenarioId, int optionIndex) {
    if (_scenarioAnswers.containsKey(scenarioId)) {
      return;
    }
    _scenarioAnswers[scenarioId] = optionIndex;
    notifyListeners();
  }

  void resetScenarios() {
    _scenarioAnswers.clear();
    notifyListeners();
  }

  void showCategory(String categoryId) {
    _phraseCategory = categoryId;
    _favoritesOnly = false;
    notifyListeners();
  }

  void showAllPhrases() {
    _phraseCategory = 'all';
    _favoritesOnly = false;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void cycleDailyPhrase() {
    _dailyOffset = (_dailyOffset + 1) % phrases.length;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget.');
    return scope!.notifier!;
  }
}
