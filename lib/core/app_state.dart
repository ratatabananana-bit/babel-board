import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../blocks/flow/flow_state.dart';
import '../module_format/block_specs.dart';
import '../module_format/path_expr.dart';
import '../modules/loaded_module.dart';
import '../modules/module_state.dart';

/// For each zone with an `exclusive` path (3.6.0): every item's group there, the first value
/// at that path. Items with no value are left out, so they never push anything out.
Map<String, Map<String, String>> zoneGroups(LoadedModule module) => {
  for (final z in module.manifest.zones)
    if (z.exclusive case final path?)
      z.id: {
        for (final list in module.collections.values)
          for (final item in list)
            if (resolvePath(item.data, path).firstOrNull case final v? when '$v'.isNotEmpty) item.id: '$v',
      },
};

/// A loaded module together with its saved state.
class OpenGame {
  OpenGame({required this.module, required this.zones, required this.flows});

  /// Builds the state for [module]: zones under `mod.<id>.zones`, and one flow state per
  /// flow (hubs walked). The first flow keeps the keys `mod.<id>.phase.*` a one-flow module
  /// always used; later ones live under `mod.<id>.flow.<flowId>.`. The zones see only the
  /// items and zones this game has, so cards of an expansion switched off stay saved but
  /// out of sight.
  factory OpenGame.load(SharedPreferences prefs, LoadedModule module) {
    final m = module.manifest;
    final byId = <String, FlowState>{};
    FlowState? first;
    for (final t in m.tabs) {
      for (final b in walkBlocks(t.block)) {
        if (b case FlowSpec f when !byId.containsKey(f.id)) {
          final prefix = first == null ? 'mod.${m.id}.' : 'mod.${m.id}.flow.${f.id}.';
          final s = FlowState(prefs, prefix: prefix, steps: [for (final step in f.steps) step.id]);
          byId[f.id] = s;
          first ??= s;
        }
      }
    }
    final zones = ZoneState(
      prefs,
      m.id,
      items: {for (final list in module.collections.values) ...list.map((i) => i.id)},
      zones: {for (final z in m.zones) z.id},
      groups: zoneGroups(module),
    );
    return OpenGame(module: module, zones: zones, flows: FlowStates(byId, first: first));
  }

  final LoadedModule module;
  final ZoneState zones;
  final FlowStates flows;

  /// The first flow's state (null without a flow); kept for callers that know one flow.
  FlowState? get flow => flows.first;

  String get id => module.manifest.id;
  String get title => module.manifest.name;
}

/// Which game is open. The app always reopens the last game played.
class AppState extends ChangeNotifier {
  AppState(this._prefs, this.games) : _activeId = _prefs.getString(lastGameKey) {
    if (games.every((g) => g.id != _activeId)) _activeId = null;
  }

  static const lastGameKey = 'app.lastGame';

  final SharedPreferences _prefs;
  List<OpenGame> games;
  String? _activeId;

  /// Replaces the installed games (after an install, update or uninstall). The open game
  /// stays open when its id is still present, now backed by the new module.
  void setGames(List<OpenGame> next) {
    games = List.unmodifiable(next);
    if (_activeId != null && games.every((g) => g.id != _activeId)) _activeId = null;
    notifyListeners();
  }

  /// Null while the Library (or first-launch picker) is showing.
  OpenGame? get active => games.where((g) => g.id == _activeId).firstOrNull;

  void open(String id) {
    if (id == _activeId || games.every((g) => g.id != id)) return;
    _activeId = id;
    _prefs.setString(lastGameKey, id);
    notifyListeners();
  }

  /// Leaves the game screen for the Library. The last game stays remembered.
  void showLibrary() {
    if (_activeId == null) return;
    _activeId = null;
    notifyListeners();
  }
}
