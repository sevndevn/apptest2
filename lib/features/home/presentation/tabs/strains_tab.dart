// lib/features/home/presentation/tabs/strains_tab.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../data/strain.dart';
import '../widgets/strain_cell.dart';
import '../../data/strain_detail_page.dart';
import '../../data/medical_condition_sheet.dart';

enum _SortKey { name, thc, cbd, yieldKey }
enum _SortOrder { none, asc, desc }

class StrainsTab extends StatefulWidget {
  const StrainsTab({super.key});

  @override
  State<StrainsTab> createState() => _StrainsTabState();
}

class _StrainsTabState extends State<StrainsTab> {
  late Future<List<Strain>> _future;

  // Search + filters
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _typeFilter = 'All'; // All | Sativa | Hybrid | Indica
  String? _medicalCondition;  // selected condition (from full-screen sheet)
  _SortKey? _sortKey;         // name/thc/cbd/yieldKey
  _SortOrder _sortOrder = _SortOrder.none; // none → asc → desc

  @override
  void initState() {
    super.initState();
    _future = _loadStrains();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<List<Strain>> _loadStrains() async {
    try {
      //Which Strain List to USE For My Instance RN, ill use og
      final jsonStr = await rootBundle.loadString('assets/strains_list_og.json');
      final decoded = json.decode(jsonStr);
      final List<dynamic> list =
          decoded is List ? decoded : (decoded['strains'] as List? ?? const []);
      return list.map((e) => Strain.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return []; // empty -> "No Strains Found"
    }
  }

  bool get _hasActiveFilters =>
      _typeFilter != 'All' ||
      _medicalCondition != null ||
      (_sortKey != null && _sortOrder != _SortOrder.none);

  void _clearFilters() {
    setState(() {
      _typeFilter = 'All';
      _medicalCondition = null;
      _sortKey = null;
      _sortOrder = _SortOrder.none;
    });
  }

  void _chooseType() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final types = ['All', 'Sativa', 'Hybrid', 'Indica'];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              runSpacing: 10,
              spacing: 10,
              children: types.map((t) {
                final selected = t == _typeFilter;
                return FilledButton.tonal(
                  onPressed: () => Navigator.of(ctx).pop(t),
                  style: FilledButton.styleFrom(
                    backgroundColor: selected ? Theme.of(ctx).colorScheme.primaryContainer : null,
                  ),
                  child: Text(t),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
    if (choice != null) setState(() => _typeFilter = choice);
  }

  void _selectSortKey(_SortKey key) {
    setState(() => _sortKey = key);
  }

  void _toggleSortOrder() {
    setState(() {
      // If no sort key yet, default to Name when toggled.
      _sortKey ??= _SortKey.name;
      switch (_sortOrder) {
        case _SortOrder.none:
          _sortOrder = _SortOrder.asc; // first press => asc
          break;
        case _SortOrder.asc:
          _sortOrder = _SortOrder.desc;
          break;
        case _SortOrder.desc:
          _sortOrder = _SortOrder.none;
          break;
      }
    });
  }

  String _resultsLabel(int n) => 'Results: $n ${n == 1 ? 'Strain' : 'Strains'}';

  List<Strain> _applyFilters(List<Strain> items) {
    Iterable<Strain> data = items;

    // Type filter
    if (_typeFilter != 'All') {
      final t = _typeFilter.toLowerCase();
      data = data.where((s) => s.type.toLowerCase() == t);
    }

    // Medical condition filter (uses strain.medicalConditions from your JSON)
    if (_medicalCondition != null && _medicalCondition!.isNotEmpty) {
      final cond = _medicalCondition!.toLowerCase();
      data = data.where((s) =>
        (s.medicalConditions ?? const [])
          .any((m) => m.toLowerCase() == cond),
      );
    }

    // Search by name
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      data = data.where((s) => s.name.toLowerCase().contains(q));
    }

    final list = data.toList();

    // Sorting
    if (_sortOrder != _SortOrder.none) {
      int cmp<T extends Comparable>(T a, T b) => a.compareTo(b);
      final sign = _sortOrder == _SortOrder.asc ? 1 : -1;

      switch (_sortKey) {
        case _SortKey.thc:
          list.sort((a, b) => sign * cmp((a.thc ?? 0), (b.thc ?? 0)));
          break;
        case _SortKey.cbd:
          list.sort((a, b) => sign * cmp((a.cbd ?? 0), (b.cbd ?? 0)));
          break;
        case _SortKey.yieldKey:
          list.sort((a, b) => sign * cmp(a.yieldScore, b.yieldScore));
          break;
        case _SortKey.name:
        default:
          list.sort((a, b) => sign * cmp(a.name.toLowerCase(), b.name.toLowerCase()));
      }
    }

    return list;
  }

  Future<void> _openMedicalConditionsSheet(List<Strain> items) async {
    // Static list of conditions for now (you can also derive from data later)
    const conditions = <String>[
      'ADD/ADHD','Anorexia','Arthritis','Asthma','Bipolar Disorder','Cancer',
      'Crohn\'s Disease','Cramps','Depression','Epilepsy','Eye Pressure','Fatigue',
      'Fibromyalgia','Gastrointestinal Disorders','Glaucoma','Headaches','Hypertension',
      'Hypotension','Insomnia','Inflammation','Lack of Appetite','Migraines',
      'Multiple Sclerosis','Muscle Spasms','Muscular Dystrophy','Nausea','Pain',
      'Phantom Limb','PMS','PTSD','Spasticity','Spinal Cord Injury','Parkinson\'s',
      'Stress','Tinnitus',
    ];

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => MedicalConditionsSheet(
        initialCondition: _medicalCondition,
        availableConditions: conditions,
      ),
    );

    if (selected != null) {
      setState(() => _medicalCondition = selected.isEmpty ? null : selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF3E5F5),
      child: FutureBuilder<List<Strain>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snap.data ?? const [];
          if (snap.hasError || items.isEmpty) {
            return const Center(child: Text('No Strains Found'));
          }

          final filtered = _applyFilters(items);

          return Column(
            children: [
              // Search field
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search strains',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),

              // Results + (center) Medical Conditions + filters/sort/clear
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: Row(
                  children: [
                    // Left: results counter
                    Expanded(
                      child: Text(
                        _resultsLabel(filtered.length),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),

                    // Center: clickable text -> full-screen sheet
                    Expanded(
                      child: Center(
                        child: TextButton(
                          onPressed: () => _openMedicalConditionsSheet(items),
                          child: Text(
                            _medicalCondition == null || _medicalCondition!.isEmpty
                                ? 'Medical Conditions'
                                : 'Condition: $_medicalCondition',
                          ),
                        ),
                      ),
                    ),

                    // Right: filter key, sort toggle, clear
                    PopupMenuButton<String>(
                      tooltip: 'Filter / Sort key',
                      icon: const Icon(Icons.filter_list),
                      onSelected: (value) async {
                        switch (value) {
                          case 'Type':
                            _chooseType();
                            break;
                          case 'THC':
                            _selectSortKey(_SortKey.thc);
                            break;
                          case 'CBD':
                            _selectSortKey(_SortKey.cbd);
                            break;
                          case 'Yield':
                            _selectSortKey(_SortKey.yieldKey);
                            break;
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'Type', child: Text('Type')),
                        PopupMenuItem(value: 'THC', child: Text('THC')),
                        PopupMenuItem(value: 'CBD', child: Text('CBD')),
                        PopupMenuItem(value: 'Yield', child: Text('Yield')),
                      ],
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: () {
                        switch (_sortOrder) {
                          case _SortOrder.none:
                            return 'Toggle sort (currently off)';
                          case _SortOrder.desc:
                            return 'Sorting: Desc';
                          case _SortOrder.asc:
                            return 'Sorting: Asc';
                        }
                      }(),
                      onPressed: _toggleSortOrder,
                      icon: Icon(
                        _sortOrder == _SortOrder.none
                            ? Icons.unfold_more
                            : _sortOrder == _SortOrder.desc
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                      ),
                    ),
                    if (_hasActiveFilters)
                      IconButton(
                        tooltip: 'Clear filters',
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
              ),

              // List view
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('No results'))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final s = filtered[i];
                          return StrainCell(
                            strain: s,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => StrainDetailPage(strain: s),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}