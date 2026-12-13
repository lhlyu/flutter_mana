import 'package:flutter/widgets.dart';

import '../../../ui/kit_ui.dart';
import '../preferences_repository.dart';
import '../preference_entry.dart';
import 'preference_editor.dart';
import 'preference_tile.dart';

class SharedPreferencesViewerContent extends StatefulWidget {
  const SharedPreferencesViewerContent({
    super.key,
    this.repository,
    this.onStatisticsChanged,
  });
  final PreferencesRepository? repository;
  final ValueChanged<AsyncSnapshot<int>>? onStatisticsChanged;
  @override
  State<SharedPreferencesViewerContent> createState() =>
      _SharedPreferencesViewerContentState();
}

enum _View { list, edit, confirm }

class _SharedPreferencesViewerContentState
    extends State<SharedPreferencesViewerContent> {
  late PreferencesRepository _repository =
      widget.repository ?? PreferencesRepository();
  final _query = TextEditingController();
  int _revision = 0;
  bool _filter = false;
  _View _view = _View.list;
  PreferenceEntry? _selected;

  @override
  void didUpdateWidget(SharedPreferencesViewerContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository == widget.repository) return;
    _repository = widget.repository ?? PreferencesRepository();
    _selected = null;
    _view = _View.list;
    _revision++;
  }

  void _open(_View view, [PreferenceEntry? entry]) => setState(() {
    _view = view;
    _selected = entry;
  });

  void _reload() => setState(() {
    _view = _View.list;
    _selected = null;
    _revision++;
  });

  void _reportStatistics(AsyncSnapshot<int> snapshot, int revision) {
    if (!mounted || revision != _revision) return;
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) {
      if (mounted && revision == _revision) {
        widget.onStatisticsChanged?.call(snapshot);
      }
    });
    binding.ensureVisualUpdate();
  }

  Future<List<PreferenceEntry>> _load() async {
    final revision = _revision;
    _reportStatistics(const AsyncSnapshot.waiting(), revision);
    try {
      final entries = await _repository.load();
      _reportStatistics(
        AsyncSnapshot.withData(ConnectionState.done, entries.length),
        revision,
      );
      return entries;
    } catch (error, stack) {
      _reportStatistics(
        AsyncSnapshot.withError(ConnectionState.done, error, stack),
        revision,
      );
      rethrow;
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: .expand,
    children: [
      Visibility(
        visible: _view == _View.list,
        maintainState: true,
        child: ExcludeFocus(
          excluding: _view != _View.list,
          child: KitScaffold(
            header: _filter
                ? KitField.search(
                    controller: _query,
                    onChanged: (_) => setState(() {}),
                  )
                : null,
            body: KitAsync<List<PreferenceEntry>>(
              key: ValueKey(_revision),
              load: _load,
              builder: (context, entries) {
                final query = _filter ? _query.text.trim().toLowerCase() : '';
                final items = query.isEmpty
                    ? entries
                    : entries
                          .where(
                            (entry) => entry.key.toLowerCase().contains(query),
                          )
                          .toList();
                if (items.isEmpty) {
                  return KitMessage(
                    kitText(
                      context,
                      entries.isEmpty ? 'common.empty' : 'common.no_matches',
                    ),
                  );
                }
                return ListView.separated(
                  primary: false,
                  physics: const ClampingScrollPhysics(),
                  padding: .zero,
                  itemCount: items.length,
                  itemBuilder: (context, i) => PreferenceTile(
                    entry: items[i],
                    onTap: () => _open(_View.edit, items[i]),
                    onDelete: () => _open(_View.confirm, items[i]),
                  ),
                  separatorBuilder: (_, _) => const KitDivider(),
                );
              },
            ),
            footer: Column(
              mainAxisSize: .min,
              children: [
                KitToolbar(
                  children: [
                    KitButton(
                      label: kitText(context, 'common.clear'),
                      icon: .clear,
                      iconOnly: true,
                      onPressed: () => _open(_View.confirm),
                    ),
                    KitButton(
                      label: kitText(context, 'common.add'),
                      icon: .add,
                      iconOnly: true,
                      onPressed: () => _open(_View.edit),
                    ),
                    KitButton(
                      label: kitText(context, 'common.refresh'),
                      icon: .refresh,
                      iconOnly: true,
                      onPressed: _reload,
                    ),
                    KitButton(
                      label: kitText(context, 'common.search'),
                      icon: .search,
                      iconOnly: true,
                      selected: _filter,
                      onPressed: () => setState(() => _filter = !_filter),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      if (_view == _View.edit)
        PreferenceEditor(
          entry: _selected,
          onClose: () => _open(_View.list),
          onSaved: _reload,
          onSave: (next) => _repository.save(_selected, next),
        ),
      if (_view == _View.confirm)
        _DeleteConfirmation(
          entry: _selected,
          repository: _repository,
          onCancel: () => _open(_View.list),
          onDeleted: _reload,
        ),
    ],
  );
}

class _DeleteConfirmation extends StatefulWidget {
  const _DeleteConfirmation({
    required this.entry,
    required this.repository,
    required this.onCancel,
    required this.onDeleted,
  });
  final PreferenceEntry? entry;
  final PreferencesRepository repository;
  final VoidCallback onCancel;
  final VoidCallback onDeleted;

  @override
  State<_DeleteConfirmation> createState() => _DeleteConfirmationState();
}

class _DeleteConfirmationState extends State<_DeleteConfirmation> {
  bool _pending = false;

  Future<void> _confirm() async {
    setState(() => _pending = true);
    try {
      final entry = widget.entry;
      if (entry == null) {
        await widget.repository.clear();
      } else {
        await widget.repository.remove(entry.key);
      }
      if (mounted) widget.onDeleted();
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    return Center(
      child: SingleChildScrollView(
        primary: false,
        padding: const .all(16),
        child: Column(
          mainAxisSize: .min,
          spacing: 12,
          children: [
            Semantics(
              liveRegion: true,
              header: true,
              child: Text(
                kitText(
                  context,
                  entry == null
                      ? 'preferences.clear_prompt'
                      : 'preferences.delete_prompt',
                ),
                textAlign: .center,
                style: const TextStyle(fontWeight: .w600),
              ),
            ),
            if (entry != null)
              Text(entry.key, style: KitStyle.code, textAlign: .center),
            Wrap(
              alignment: .center,
              spacing: 12,
              children: [
                KitButton(
                  label: kitText(context, 'common.cancel'),
                  onPressed: _pending ? null : widget.onCancel,
                ),
                KitButton(
                  label: kitText(
                    context,
                    entry == null
                        ? 'common.confirm_clear'
                        : 'common.confirm_delete',
                  ),
                  destructive: true,
                  onPressed: _confirm,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
