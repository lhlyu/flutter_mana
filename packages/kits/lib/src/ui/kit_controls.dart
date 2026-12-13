import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_mana/flutter_mana_widgets.dart';

import '../i18n/kit_localizations.dart';
import 'kit_style.dart';
import 'kit_button.dart';
import 'kit_icons.dart';
import 'kit_selection.dart';

export 'kit_choices.dart';

class KitCopyButton extends StatelessWidget {
  const KitCopyButton(this.text, {super.key, this.label, this.iconOnly = true});
  final String text;
  final String? label;
  final bool iconOnly;

  @override
  Widget build(BuildContext context) =>
      _CopyAction(key: ValueKey(text), button: this);
}

// A recycled row must not inherit a previous value's pending or completed copy.
class _CopyAction extends StatefulWidget {
  const _CopyAction({super.key, required this.button});
  final KitCopyButton button;
  @override
  State<_CopyAction> createState() => _CopyActionState();
}

class _CopyActionState extends State<_CopyAction> {
  Timer? _feedback;

  @override
  void dispose() {
    _feedback?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    if (_feedback != null) {
      _feedback!.cancel();
      setState(() => _feedback = null);
    }
    await Clipboard.setData(ClipboardData(text: widget.button.text));
    if (!mounted) return;
    setState(() {
      _feedback = Timer(
        const Duration(seconds: 2),
        () => setState(() => _feedback = null),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final copied = _feedback != null;
    return Semantics(
      liveRegion: copied,
      child: KitButton(
        label: copied
            ? kitText(context, 'common.copied')
            : widget.button.label ?? kitText(context, 'common.copy'),
        icon: copied ? .check : .copy,
        iconOnly: widget.button.iconOnly,
        onPressed: _copy,
      ),
    );
  }
}

class KitToolbar extends StatelessWidget {
  const KitToolbar({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: KitStyle.surface,
      border: Border(top: BorderSide(color: KitStyle.border)),
    ),
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: .spaceEvenly,
        crossAxisAlignment: .center,
        children: children,
      ),
    ),
  );
}

class KitToggle extends StatelessWidget {
  const KitToggle({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
  });
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    child: ManaButton(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      child: Row(
        spacing: 10,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: value ? KitStyle.accent : KitStyle.surface,
              border: Border.all(
                color: value ? KitStyle.accent : KitStyle.muted,
              ),
              borderRadius: .circular(4),
            ),
            child: value
                ? const Center(
                    child: KitGlyph(.check, size: 16, color: KitStyle.surface),
                  )
                : null,
          ),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: KitStyle.text),
            ),
          ),
        ],
      ),
    ),
  );
}

class KitField extends StatefulWidget {
  const KitField({
    super.key,
    required this.controller,
    this.label,
    this.hintText,
    this.onChanged,
    this.maxLines = 1,
    this.readOnly = false,
  }) : search = false,
       autofocus = false;

  const KitField.search({
    super.key,
    required this.controller,
    required this.onChanged,
    this.autofocus = false,
  }) : search = true,
       label = null,
       hintText = null,
       maxLines = 1,
       readOnly = false;

  final bool search;
  final bool autofocus;
  final TextEditingController controller;
  final String? label;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final int? maxLines;
  final bool readOnly;
  @override
  State<KitField> createState() => _KitFieldState();
}

class _KitFieldState extends State<KitField> {
  final _focus = FocusNode();
  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(ManaStyle.textStyle);
    final input = EditableText(
      controller: widget.controller,
      focusNode: _focus,
      autofocus: widget.autofocus,
      textInputAction: widget.search ? TextInputAction.search : null,
      autocorrect: !widget.search,
      enableSuggestions: !widget.search,
      style: style,
      cursorColor: KitStyle.accent,
      backgroundCursorColor: KitStyle.muted,
      maxLines: widget.maxLines,
      readOnly: widget.readOnly,
      selectionColor: KitStyle.accent.withValues(alpha: .2),
      selectionControls: kitSelectionControls,
      contextMenuBuilder: (context, state) => KitSelectionMenu(
        anchors: state.contextMenuAnchors,
        items: state.contextMenuButtonItems,
      ),
      onChanged: widget.onChanged,
    );
    final hintText = widget.search
        ? kitText(context, 'common.search')
        : widget.hintText;
    final field = Semantics(
      textField: true,
      label: widget.label ?? hintText,
      child: hintText == null
          ? input
          : Stack(
              alignment: .topStart,
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: widget.controller,
                  builder: (context, value, child) =>
                      value.text.isEmpty ? child! : const SizedBox(),
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: Text(
                        hintText,
                        style: style.copyWith(color: KitStyle.muted),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                    ),
                  ),
                ),
                input,
              ],
            ),
    );
    return Padding(
      padding: const .all(8),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 4,
        children: [
          if (widget.label case final label?)
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: KitStyle.muted),
            ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: _focus.requestFocus,
            child: ListenableBuilder(
              listenable: _focus,
              builder: (context, child) => Container(
                decoration: BoxDecoration(
                  color: _focus.hasFocus ? KitStyle.surface : KitStyle.subtle,
                  border: Border.all(
                    color: _focus.hasFocus ? KitStyle.accent : KitStyle.border,
                  ),
                  borderRadius: .circular(6),
                ),
                child: child,
              ),
              child: widget.search
                  ? TextFieldTapRegion(
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const .all(10),
                              child: field,
                            ),
                          ),
                          ValueListenableBuilder<TextEditingValue>(
                            valueListenable: widget.controller,
                            builder: (context, value, _) => value.text.isEmpty
                                ? const SizedBox.shrink()
                                : KitButton(
                                    label: kitText(
                                      context,
                                      'common.clear_search',
                                    ),
                                    icon: .close,
                                    iconOnly: true,
                                    onPressed: () {
                                      widget.controller.clear();
                                      _focus.requestFocus();
                                      widget.onChanged?.call('');
                                    },
                                  ),
                          ),
                        ],
                      ),
                    )
                  : Padding(padding: const .all(10), child: field),
            ),
          ),
        ],
      ),
    );
  }
}
