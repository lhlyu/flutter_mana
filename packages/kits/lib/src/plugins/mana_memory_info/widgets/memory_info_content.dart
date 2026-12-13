import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:vm_service/vm_service.dart' show ClassHeapStats;

import '../../../ui/kit_ui.dart';
import '../utils/memory_service.dart';
import 'memory_detail.dart';

class MemoryInfoContent extends StatefulWidget {
  const MemoryInfoContent({super.key, this.service});
  final MemoryService? service;
  @override
  State<MemoryInfoContent> createState() => _MemoryInfoContentState();
}

class _MemoryInfoContentState extends State<MemoryInfoContent> {
  late MemoryService _service = widget.service ?? MemoryService();
  final _query = TextEditingController();
  bool _private = false;
  String _sort = 'Size';
  bool _ascending = false;
  int _revision = 0;
  ClassHeapStats? _selected;
  @override
  void didUpdateWidget(MemoryInfoContent old) {
    super.didUpdateWidget(old);
    if (old.service == widget.service) return;
    if (old.service == null) unawaited(_service.close());
    _service = widget.service ?? MemoryService();
    _selected = null;
    _revision++;
  }

  @override
  void dispose() {
    _query.dispose();
    if (widget.service == null) unawaited(_service.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: .expand,
    children: [
      Visibility(
        visible: _selected == null,
        maintainState: true,
        child: ExcludeFocus(
          excluding: _selected != null,
          child: KitAsync<MemorySnapshot>(
            key: ValueKey(_revision),
            load: _service.load,
            builder: (context, snapshot) {
              final query = _query.text.trim().toLowerCase();
              final items = snapshot.classes
                  .where(
                    (item) =>
                        (_private ||
                            !(item.classRef?.name?.startsWith('_') ?? false)) &&
                        (query.isEmpty ||
                            '${item.classRef?.name} ${item.classRef?.location?.script?.uri}'
                                .toLowerCase()
                                .contains(query)),
                  )
                  .toList();
              items.sort((a, b) {
                final result = switch (_sort) {
                  'Size' => (a.bytesCurrent ?? 0).compareTo(
                    b.bytesCurrent ?? 0,
                  ),
                  'Count' => (a.instancesCurrent ?? 0).compareTo(
                    b.instancesCurrent ?? 0,
                  ),
                  _ => (a.classRef?.name ?? '').compareTo(
                    b.classRef?.name ?? '',
                  ),
                };
                return _ascending ? result : -result;
              });
              return KitScaffold(
                header: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    KitField.search(
                      controller: _query,
                      onChanged: (_) => setState(() {}),
                    ),
                    KitToggle(
                      label: kitText(
                        context,
                        'memory_info.hide_private_classes',
                      ),
                      value: !_private,
                      onChanged: (value) => setState(() => _private = !value),
                    ),
                    KitToolbar(
                      children: [
                        for (final (field, key) in [
                          ('Size', 'memory_info.size'),
                          ('Count', 'memory_info.number'),
                          ('Class', 'memory_info.class_name'),
                        ])
                          KitButton(
                            label: kitText(context, key),
                            selected: _sort == field,
                            icon: _sort != field
                                ? .sort
                                : _ascending
                                ? .sortAsc
                                : .sortDesc,
                            onPressed: () => setState(() {
                              if (_sort == field) {
                                _ascending = !_ascending;
                              } else {
                                _sort = field;
                                _ascending = field == 'Class';
                              }
                            }),
                          ),
                        KitButton(
                          label: kitText(context, 'common.refresh'),
                          icon: .refresh,
                          iconOnly: true,
                          onPressed: () => setState(() => _revision++),
                        ),
                      ],
                    ),
                  ],
                ),
                body: CustomScrollView(
                  primary: false,
                  physics: const ClampingScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: KitDataTable({
                        'PID': snapshot.vm.pid,
                        'CPU': snapshot.vm.hostCPU,
                        'VM': snapshot.vm.version,
                        'Heap': MemoryService.formatBytes(
                          snapshot.usage.heapUsage ?? 0,
                        ),
                        'Capacity': MemoryService.formatBytes(
                          snapshot.usage.heapCapacity ?? 0,
                        ),
                        'External': MemoryService.formatBytes(
                          snapshot.usage.externalUsage ?? 0,
                        ),
                        'Classes': items.length,
                      }),
                    ),
                    if (items.isEmpty)
                      SliverToBoxAdapter(
                        child: KitMessage(
                          kitText(
                            context,
                            snapshot.classes.isEmpty
                                ? 'common.empty'
                                : 'common.no_matches',
                          ),
                        ),
                      ),
                    SliverList.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return ManaButton(
                          onPressed: () => setState(() => _selected = item),
                          padding: const .all(10),
                          child: Column(
                            crossAxisAlignment: .stretch,
                            spacing: 4,
                            children: [
                              Text(
                                item.classRef?.name ?? '—',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: .w600,
                                ),
                              ),
                              Wrap(
                                spacing: 12,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    '${kitText(context, 'memory_info.number')}: ${item.instancesCurrent ?? 0}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: KitStyle.muted,
                                    ),
                                  ),
                                  Text(
                                    MemoryService.formatBytes(
                                      item.bytesCurrent ?? 0,
                                    ),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      if (_selected case final item?)
        MemoryDetail(
          detail: item,
          service: _service,
          onClose: () => setState(() => _selected = null),
        ),
    ],
  );
}
