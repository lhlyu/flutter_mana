import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../widgets/mana_overlay.dart';
import '../widgets/mana_style.dart';
import 'mana_controller.dart';
import 'mana_pluggable.dart';
import 'mana_scope.dart';

/// Standalone host; use .builder inside an existing app.
class ManaWidget extends StatefulWidget {
  final Widget child;
  final ManaController? controller;
  final List<ManaPluggable> plugins;
  final bool enable;
  final TransitionBuilder? overlayBuilder;
  final BackButtonDispatcher? backButtonDispatcher;
  final bool _embedded;

  const ManaWidget({
    super.key,
    required this.child,
    this.controller,
    this.plugins = const [],
    this.enable = true,
    this.overlayBuilder,
  }) : _embedded = false,
       backButtonDispatcher = null;

  /// Router hosts must pass their BackButtonDispatcher.
  const ManaWidget.builder({
    super.key,
    required this.child,
    this.controller,
    this.plugins = const [],
    this.enable = true,
    this.overlayBuilder,
    this.backButtonDispatcher,
  }) : _embedded = true;

  @override
  State<ManaWidget> createState() => _ManaWidgetState();
}

class _ManaWidgetState extends State<ManaWidget> with WidgetsBindingObserver {
  static final _supportedLocales = [
    const Locale('en'),
    for (final language in kWidgetsSupportedLanguages)
      if (language != 'en') Locale(language),
  ];
  late ManaController _controller;
  late bool _ownsController;
  ChildBackButtonDispatcher? _backDispatcher;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _attachController();
    _configureBackDispatcher();
  }

  void _attachController() {
    if (widget.controller != null && widget.plugins.isNotEmpty) {
      throw ArgumentError(
        'Pass either controller or initial plugins, not both.',
      );
    }
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ManaController(plugins: widget.plugins);
    _controller.attach(this);
    if (widget.enable) _start();
  }

  void _start() {
    // initialize() reports errors through the controller.
    unawaited(_controller.initialize().catchError((Object _) {}));
  }

  void _detachController() {
    _controller.detach(this);
    if (_ownsController) unawaited(_controller.close());
  }

  void _configureBackDispatcher() {
    _backDispatcher?.removeCallback(_onBack);
    final child = widget.backButtonDispatcher
        ?.createChildBackButtonDispatcher();
    _backDispatcher = child;
    child?.addCallback(_onBack);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && child != null && identical(child, _backDispatcher)) {
        child.takePriority();
      }
    });
  }

  Future<bool> _onBack() async => widget.enable && _controller.handleBack();

  @override
  Future<bool> didPopRoute() async {
    if (widget._embedded) return false;
    return _onBack();
  }

  @override
  void didUpdateWidget(ManaWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detachController();
      _attachController();
    } else if (widget.enable && !oldWidget.enable) {
      _start();
    } else if (!widget.enable && oldWidget.enable) {
      final controller = _controller;
      scheduleMicrotask(() {
        if (controller.isClosed) return;
        if (mounted && identical(controller, _controller) && widget.enable) {
          return;
        }
        controller.closePluginPanel();
        unawaited(controller.closePlugin());
      });
    }
    if (oldWidget.backButtonDispatcher != widget.backButtonDispatcher) {
      _configureBackDispatcher();
    }
  }

  @override
  void dispose() {
    _backDispatcher?.removeCallback(_onBack);
    WidgetsBinding.instance.removeObserver(this);
    _detachController();
    super.dispose();
  }

  Widget _buildHost() => ManaScope(
    key: ObjectKey(_controller),
    controller: _controller,
    child: Stack(
      fit: .expand,
      children: [
        RepaintBoundary(key: _controller.rootKey, child: widget.child),
        Positioned.fill(
          child: _ManaOverlayHost(
            controller: _controller,
            overlayBuilder: widget.overlayBuilder,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (!widget.enable) return widget.child;
    if (widget._embedded) return _buildHost();
    return WidgetsApp(
      color: ManaStyle.surface,
      textStyle: ManaStyle.textStyle,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [GlobalWidgetsLocalizations.delegate],
      supportedLocales: _supportedLocales,
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        transitionDuration: .zero,
        reverseTransitionDuration: .zero,
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
      ),
      home: _buildHost(),
    );
  }
}

class _ManaOverlayHost extends StatefulWidget {
  const _ManaOverlayHost({required this.controller, this.overlayBuilder});
  final ManaController controller;
  final TransitionBuilder? overlayBuilder;

  @override
  State<_ManaOverlayHost> createState() => _ManaOverlayHostState();
}

class _ManaOverlayHostState extends State<_ManaOverlayHost> {
  late bool _ready;
  late bool _visible;

  @override
  void initState() {
    super.initState();
    _sync();
    widget.controller.addListener(_onChanged);
  }

  void _sync() {
    _ready = widget.controller.isReady;
    _visible = widget.controller.state.overlayVisible;
  }

  void _onChanged() {
    final ready = widget.controller.isReady;
    final visible = widget.controller.state.overlayVisible;
    if (ready == _ready && visible == _visible) return;
    setState(() {
      _ready = ready;
      _visible = visible;
    });
  }

  @override
  void didUpdateWidget(_ManaOverlayHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChanged);
      _sync();
      widget.controller.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    const overlay = ManaOverlay();
    return Offstage(
      offstage: !_visible,
      child: TickerMode(
        enabled: _visible,
        child: ExcludeFocus(
          excluding: !_visible,
          child: LayoutBuilder(
            builder: (context, constraints) => MediaQuery(
              data: MediaQuery.of(context).copyWith(size: constraints.biggest),
              child: Builder(
                builder: (context) => Overlay.wrap(
                  child: DefaultTextStyle(
                    style: ManaStyle.textStyle,
                    child: IconTheme(
                      data: const IconThemeData(
                        color: ManaStyle.text,
                        size: 24,
                      ),
                      child:
                          widget.overlayBuilder?.call(context, overlay) ??
                          overlay,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
