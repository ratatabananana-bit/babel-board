/// Checks a module before it is installed or shown. Shared by the app and the CLI tools.
library;

import '../app_version.dart';
import 'block_specs.dart';
import 'filter.dart';
import 'manifest.dart';
import 'path_expr.dart';
import 'spec_json.dart';

class ValidationIssue {
  ValidationIssue(this.path, this.message, {this.fatal = true});

  /// Where in `module.json` (or `collections.<id>[n].<field>`) the problem is.
  final String path;
  final String message;
  final bool fatal;

  @override
  String toString() => '${fatal ? 'ERROR' : 'WARN'} $path: $message';
}

const kNeedsNewerApp = 'This game needs a newer Babel Board';
const kZoneAccents = {'amber', 'mint', 'violet'};

/// Compares `x.y.z` versions; missing parts count as 0.
int compareVersions(String a, String b) {
  List<int> parts(String v) => v.split('.').map((s) => int.tryParse(s.trim()) ?? 0).toList();
  final pa = parts(a), pb = parts(b);
  final n = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < n; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}

final _driveLetter = RegExp(r'^[A-Za-z]:');
final _plainName = RegExp(r'^[A-Za-z0-9_-]+$');

final _moduleId = RegExp(r'^[a-z0-9][a-z0-9._-]*$');

/// True for collection names: letters, digits, `-` and `_` (they become file names).
bool isPlainName(String name) => _plainName.hasMatch(name);

/// True for module ids: lowercase letters, digits, `-`, `_` and `.`, starting with a letter
/// or digit. An id names a folder of the store, so it can never be a path.
bool isModuleId(String id) => _moduleId.hasMatch(id);

/// The issue with an image value at [path], or null when it is absent, empty or a safe ref.
ValidationIssue? imageRefIssue(String path, Object? ref) {
  if (ref == null) return null;
  if (ref is! String) return ValidationIssue(path, 'Image should be a path or https link');
  if (ref.isEmpty || isSafeImageRef(ref)) return null;
  return ValidationIssue(
    path,
    'Image must be an https link or a relative path inside the module (no "..", no leading slash or drive letter): "$ref"',
  );
}

/// What a module's `format` and `minAppVersion` say about this app: nothing, or that the
/// module needs a newer Babel Board. Shared by games and expansions.
List<ValidationIssue> versionIssues(int format, String minAppVersion, String appVersion) => [
  if (format > kModuleFormat)
    ValidationIssue('format', '$kNeedsNewerApp (module format $format, app understands $kModuleFormat)'),
  if (compareVersions(minAppVersion, appVersion) > 0)
    ValidationIssue('minAppVersion', '$kNeedsNewerApp (needs $minAppVersion, this is $appVersion)'),
];

/// True for `https://…` links and relative paths that stay inside the module folder.
bool isSafeImageRef(String ref) {
  if (ref.startsWith('https://')) return true;
  if (ref.contains('://')) return false;
  if (ref.startsWith('/') || ref.startsWith(r'\')) return false;
  if (_driveLetter.hasMatch(ref)) return false;
  final parts = ref.replaceAll(r'\', '/').split('/');
  return !parts.contains('..');
}

/// Validates the manifest JSON plus the resolved item lists of its collections.
/// Inline collections need no entry in [collections]; they are read from the manifest
/// unless [collections] has a list for them (a game merged with its expansions).
List<ValidationIssue> validateModule(
  Map<String, dynamic> manifestJson, {
  required Map<String, List<Map<String, dynamic>>> collections,
  String appVersion = kAppVersion,
}) => checkModule(manifestJson, collections: collections, appVersion: appVersion).issues;

/// Parses and validates in one go, so a loader can keep the manifest it checked.
/// [manifest] is null when the header of `module.json` could not be read; every element
/// that failed to parse is an issue and is left out of the manifest.
({ModuleManifest? manifest, List<ValidationIssue> issues}) checkModule(
  Map<String, dynamic> manifestJson, {
  required Map<String, List<Map<String, dynamic>>> collections,
  String appVersion = kAppVersion,
}) {
  final issues = <ValidationIssue>[];
  void fatal(String path, String message) => issues.add(ValidationIssue(path, message));
  void report(SpecFormatException e) => fatal(e.path, e.message);

  for (final k in ['format', 'id', 'name', 'version', 'minAppVersion']) {
    if (manifestJson[k] == null) fatal(k, 'Missing required field "$k"');
  }
  // An expansion only holds what it adds; it becomes a game merged into its base.
  if (manifestJson['expands'] case final expands?) {
    final base = expands is Map ? expands['id'] : expands;
    fatal('expands', 'This is an expansion for "$base", not a game');
  }
  if (issues.isNotEmpty) return (manifest: null, issues: issues);

  final ModuleManifest m;
  try {
    m = ModuleManifest.parse(manifestJson, report: report);
  } on SpecFormatException catch (e) {
    report(e);
    return (manifest: null, issues: issues);
  } on FormatException catch (e) {
    fatal('module.json', e.message);
    return (manifest: null, issues: issues);
  } on TypeError {
    fatal('module.json', 'A value has the wrong type (e.g. a number where text belongs)');
    return (manifest: null, issues: issues);
  }

  issues.addAll(versionIssues(m.format, m.minAppVersion, appVersion));
  // Read from the JSON: a tab that failed to parse is already an issue of its own.
  final rawTabs = manifestJson['tabs'];
  if (rawTabs == null || (rawTabs is List && rawTabs.isEmpty)) fatal('tabs', 'A module needs at least one tab');
  if (rawTabs is List) {
    // From the JSON too, so the path counts tabs that failed to parse.
    final tabIds = <String>{};
    for (var i = 0; i < rawTabs.length; i++) {
      if (rawTabs[i] case {'id': final String id} when !tabIds.add(id)) fatal('tabs[$i].id', 'Duplicate tab id "$id"');
    }
  }

  void checkImage(String path, Object? ref) {
    if (imageRefIssue(path, ref) case final issue?) issues.add(issue);
  }

  checkImage('icon', m.icon);
  for (final e in m.symbols.entries) {
    checkImage('symbols.${e.key}', e.value);
  }

  final zoneIds = <String>{};
  for (var i = 0; i < m.zones.length; i++) {
    final z = m.zones[i];
    if (!zoneIds.add(z.id)) fatal('zones[$i].id', 'Duplicate zone id "${z.id}"');
    if (!kZoneAccents.contains(z.accent)) {
      fatal('zones[$i].accent', 'Accent must be one of ${kZoneAccents.join(', ')}: "${z.accent}"');
    }
  }

  /// A collection's items: the list handed in (read from its file, or merged from a game's
  /// expansions) wins over the manifest's inline list; null when neither exists.
  List<Map<String, dynamic>>? itemsGiven(String name, CollectionSpec spec) =>
      collections[name] ?? (spec.isInline ? spec.inlineItems : null);

  // Collections: resolved items, unique ids, safe image refs, unverified count.
  for (final e in m.collections.entries) {
    final name = e.key;
    final spec = e.value;
    if (!isPlainName(name)) {
      fatal('collections.$name', 'Collection names may only use letters, digits, "-" and "_"');
      continue;
    }
    final items = itemsGiven(name, spec);
    if (items == null) {
      fatal('collections.$name', 'Collection file "${spec.path}" was not loaded');
      continue;
    }
    final ids = <String>{};
    var unverified = 0;
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final id = item[spec.idField];
      if (id is! String || id.isEmpty) {
        fatal('collections.$name[$i].${spec.idField}', 'Every item needs a text id');
      } else if (!ids.add(id)) {
        fatal('collections.$name[$i].${spec.idField}', 'Duplicate item id "$id"');
      }
      checkImage('collections.$name[$i].${spec.imageField}', item[spec.imageField]);
      if (spec.backImageField case final back?) checkImage('collections.$name[$i].$back', item[back]);
      if (item['verified'] == false) unverified++;
    }
    if (unverified > 0) {
      issues.add(
        ValidationIssue(
          'collections.$name',
          '$unverified item${unverified == 1 ? '' : 's'} marked verified: false',
          fatal: false,
        ),
      );
    }
  }

  // The parsers did the shape checks while the manifest was parsed, so a module that got
  // this far never fails while a tab is drawn. What is left to check is what a parser
  // cannot know: that the zones and collections a spec names exist.

  void checkZoneId(String path, String? id) {
    if (!zoneIds.contains(id)) fatal(path, 'Unknown zone "$id"');
  }

  void requireCollection(String path, String name) {
    if (!m.collections.containsKey(name)) fatal(path, 'Unknown collection "$name"');
  }

  List<Map<String, dynamic>> itemsOf(String name, CollectionSpec spec) => itemsGiven(name, spec) ?? const [];

  void checkFilter(String path, ItemFilter? f) {
    if (f == null) return;
    if (f.zone case final zone?) checkZoneId('$path.zone', zone);
    for (var i = 0; i < f.where.length; i++) {
      if (f.where[i].inZone case final z?) checkZoneId('$path.where[$i].inZone', z);
    }
  }

  // Item sheets.
  for (final e in m.collections.entries) {
    final p = 'collections.${e.key}.sheet';
    final sheet = e.value.sheet;
    for (final side in sheet.swipe.sides.entries) {
      checkZoneId('$p.swipe.${side.key}', side.value);
    }
    for (var i = 0; i < sheet.zones.length; i++) {
      checkZoneId('$p.zones[$i]', sheet.zones[i]);
    }
    // 3.7.0: `stages` lists items of the same collection, the item itself among them; a stage
    // that names nothing is left out of the switcher.
    if (sheet.stages case final s?) {
      final items = itemsOf(e.key, e.value);
      final ids = {for (final it in items) '${it[e.value.idField]}'};
      final dangling = items.where((it) => resolvePath(it, s.path).any((v) => !ids.contains('$v'))).length;
      final outside = items.where((it) {
        final list = resolvePath(it, s.path).map((v) => '$v').toList();
        return list.isNotEmpty && !list.contains('${it[e.value.idField]}');
      }).length;
      for (final (n, what) in [
        (dangling, 'names an id that is no item of "${e.key}"'),
        (outside, 'does not list the item itself'),
      ]) {
        if (n > 0) {
          issues.add(ValidationIssue('$p.stages', '$n item${n == 1 ? '' : 's'} whose "${s.path}" $what', fatal: false));
        }
      }
    }
  }

  void checkCardList(String path, CardListSpec list) {
    requireCollection('$path.collection', list.collection);
    checkFilter('$path.filter', list.filter);
  }

  void checkZone(String path, ZoneBlockSpec z) {
    checkZoneId('$path.zone', z.zone);
    if (z.list case final list?) checkCardList('$path.list', list);
  }

  /// A step (also the flow's `setup`): its actions and card checklist name real things.
  void checkStep(String path, StepSpec s) {
    for (var i = 0; i < s.checklist.length; i++) {
      final action = s.checklist[i].action;
      if (action == null) continue;
      final at = '$path.checklist[$i].action';
      switch (action.type) {
        case 'clearZone':
          checkZoneId('$at.zone', action.zone);
        case 'moveZone':
          for (var k = 0; k < action.from.length; k++) {
            checkZoneId('$at.from[$k]', action.from[k]);
          }
          checkZoneId('$at.to', action.to);
        case 'clearZones':
          for (var k = 0; k < action.zones.length; k++) {
            checkZoneId('$at.zones[$k]', action.zones[k]);
          }
      }
    }
    if (s.cardChecklist case final cc?) {
      requireCollection('$path.cardChecklist.collection', cc.collection);
      checkFilter('$path.cardChecklist.filter', cc.filter);
    }
  }

  final flowIds = <String>{};
  void checkBlock(String path, BlockSpec spec) {
    switch (spec) {
      case GallerySpec g:
        requireCollection('$path.collection', g.collection);
        checkFilter('$path.filter', g.filter);
        if (g.opens == 'toggle') checkZoneId('$path.toggleZone', g.toggleZone);
        if (g.groups case final gr?) {
          requireCollection('$path.groups.by', gr.by);
          final bySpec = m.collections[gr.by];
          final spec = m.collections[g.collection];
          if (bySpec != null && spec != null) {
            // Items whose group value names no group tile are reachable only through
            // search: worth a warning, not a refusal.
            final groupIds = {for (final it in itemsOf(gr.by, bySpec)) '${it[bySpec.idField]}'};
            final orphans = itemsOf(g.collection, spec)
                .where((it) => !resolvePath(it, gr.path).any((v) => groupIds.contains('$v')))
                .length;
            if (orphans > 0) {
              issues.add(
                ValidationIssue(
                  'collections.${g.collection}',
                  '$orphans item${orphans == 1 ? '' : 's'} whose "${gr.path}" names no item of "${gr.by}"',
                  fatal: false,
                ),
              );
            }
          }
        }
      case BoardSpec board:
        for (var i = 0; i < board.zones.length; i++) {
          checkZone('$path.children[$i]', board.zones[i]);
        }
      case ZoneBlockSpec z:
        checkZone(path, z);
      case CardListSpec list:
        checkCardList(path, list);
      case FlowSpec f:
        if (!flowIds.add(f.id)) fatal(path, 'Flow id "${f.id}" is used twice; give each flow its own id');
        if (f.setup case final setup?) checkStep('$path.setup', setup);
        for (var i = 0; i < f.steps.length; i++) {
          checkStep('$path.children[$i]', f.steps[i]);
        }
      case StepSpec s:
        // A step outside a flow does nothing; checked here only for its own settings.
        checkStep(path, s);
      case HubSpec h:
        for (var i = 0; i < h.entries.length; i++) {
          checkBlock('$path.children[$i]', h.entries[i]);
        }
      case HubEntrySpec e:
        checkImage('$path.image', e.image);
        checkBlock('$path.block', e.block);
      case TextSpec t:
        // 3.7.0: picture paragraphs name module pictures like any other image ref.
        for (var i = 0; i < t.paragraphs.length; i++) {
          if (TextSpec.pictureOf(t.paragraphs[i]) case final pic?) checkImage('$path.paragraphs[$i]', pic.ref);
        }
    }
  }

  for (var i = 0; i < m.tabs.length; i++) {
    checkBlock('tabs[$i].block', m.tabs[i].block);
  }
  return (manifest: m, issues: issues);
}
