import 'dart:async';

import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';

class AirportSearchField extends StatefulWidget {
  final AirportsApi api;
  final ValueChanged<Airport> onSelected;
  final VoidCallback? onClear;
  final String hintText;
  final bool clearOnSelect;
  final Airport? selectedAirport;
  final InputDecoration? decoration;
  final int? excludeAirportId;

  const AirportSearchField({
    super.key,
    required this.api,
    required this.onSelected,
    this.onClear,
    this.hintText = 'Rechercher un aéroport',
    this.clearOnSelect = false,
    this.selectedAirport,
    this.decoration,
    this.excludeAirportId,
  });

  @override
  State<AirportSearchField> createState() => _AirportSearchFieldState();
}

class _AirportSearchFieldState extends State<AirportSearchField> {
  static const _searchDebounceDuration = Duration(milliseconds: 350);

  late final SearchController _searchController;
  Timer? _debounceTimer;
  Completer<List<Airport>>? _pendingSearchCompleter;
  final ValueNotifier<bool> _isSearchingNotifier = ValueNotifier(false);
  int _searchGeneration = 0;

  @override
  void initState() {
    super.initState();
    _searchController = SearchController();
    _syncControllerText();
  }

  @override
  void didUpdateWidget(covariant AirportSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncControllerText();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _pendingSearchCompleter?.complete(const []);
    try {
      if (_searchController.isOpen) {
        _searchController.closeView(null);
      }
    } catch (_) {
    }
    _searchController.dispose();
    _isSearchingNotifier.dispose();
    super.dispose();
  }

  void _syncControllerText() {
    final nextText = widget.clearOnSelect
        ? ''
        : _displayLabel(widget.selectedAirport);
    if (_searchController.text != nextText) {
      _searchController.text = nextText;
    }
  }

  String _displayLabel(Airport? airport) {
    if (airport?.id == null) return '';
    return '${airport!.name} (${airport.id})';
  }

  Future<List<Airport>> _searchAirports(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    _debounceTimer?.cancel();
    _pendingSearchCompleter?.complete(const []);
    final completer = Completer<List<Airport>>();
    _pendingSearchCompleter = completer;

    _debounceTimer = Timer(_searchDebounceDuration, () async {
      try {
        final response = await widget.api.getAirportListResource(
          search: trimmed,
          perPage: 20,
        );
        if (!completer.isCompleted) {
          completer.complete(response.data?.items?.toList() ?? const []);
        }
      } catch (e) {
        debugPrint(e.toString());
        if (!completer.isCompleted) {
          completer.complete(const []);
        }
      } finally {
        if (_pendingSearchCompleter == completer) {
          _pendingSearchCompleter = null;
        }
      }
    });

    return completer.future;
  }

  void _handleSelection(SearchController controller, Airport airport) {
    widget.onSelected(airport);
    final nextText = widget.clearOnSelect ? '' : _displayLabel(airport);
    controller.closeView(nextText);
    _searchController.text = nextText;
  }

  void _handleClear() {
    widget.onClear?.call();
    _searchController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final hasDecoration = widget.decoration != null;

    return SearchAnchor(
      searchController: _searchController,
      isFullScreen: true,
      viewHintText: widget.hintText,
      viewBuilder: (suggestions) {
        return Column(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: _isSearchingNotifier,
              builder: (_, isSearching, __) => isSearching
                  ? const LinearProgressIndicator()
                  : const SizedBox.shrink(),
            ),
            Expanded(child: ListView(children: suggestions.toList())),
          ],
        );
      },
      builder: (context, controller) {
        final value = widget.clearOnSelect
            ? ''
            : _displayLabel(widget.selectedAirport);
        final hasValue = value.trim().isNotEmpty;

        if (!hasDecoration) {
          return SearchBar(
            controller: controller,
            hintText: widget.hintText,
            leading: const Icon(Icons.search),
            trailing: [
              if (widget.onClear != null && hasValue)
                IconButton(
                  onPressed: _handleClear,
                  icon: const Icon(Icons.close),
                  tooltip: 'Effacer',
                ),
            ],
            onTap: controller.openView,
            onChanged: (_) {
              if (!controller.isOpen) controller.openView();
            },
          );
        }

        final colorScheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final effectiveDecoration = widget.decoration!.copyWith(
          hintText: widget.hintText,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          suffixIcon: widget.onClear != null && hasValue
              ? Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Tooltip(
                    message: 'Effacer',
                    child: InkWell(
                      onTap: _handleClear,
                      borderRadius: BorderRadius.circular(10),
                      child: const SizedBox(
                        width: 20,
                        height: 20,
                        child: Icon(Icons.close, size: 18),
                      ),
                    ),
                  ),
                )
              : widget.decoration?.suffixIcon,
          prefixIcon:
              widget.decoration?.prefixIcon ??
              const Icon(Icons.search, size: 20),
        );

        final border = effectiveDecoration.border;
        final shape = border is OutlineInputBorder
            ? RoundedRectangleBorder(borderRadius: border.borderRadius)
            : RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
        final contentPadding =
            effectiveDecoration.contentPadding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18);
        final labelText = effectiveDecoration.labelText;
        final prefixIcon = effectiveDecoration.prefixIcon;
        final suffixIcon = effectiveDecoration.suffixIcon;

        return Material(
          color:
              effectiveDecoration.fillColor ?? colorScheme.surfaceContainerLow,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: shape,
            onTap: controller.openView,
            child: Padding(
              padding: contentPadding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (prefixIcon != null) ...[
                    prefixIcon,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: labelText == null
                        ? Text(
                            hasValue ? value : widget.hintText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: hasValue
                                ? textTheme.bodyLarge
                                : textTheme.bodyLarge?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                labelText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelMedium?.copyWith(
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hasValue ? value : widget.hintText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: hasValue
                                    ? textTheme.bodyLarge
                                    : textTheme.bodyLarge?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                              ),
                            ],
                          ),
                  ),
                  if (suffixIcon != null) ...[
                    const SizedBox(width: 8),
                    suffixIcon,
                  ],
                ],
              ),
            ),
          ),
        );
      },
      suggestionsBuilder: (context, controller) async {
        final colorScheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final query = controller.text.trim();

        if (query.isEmpty) {
          _isSearchingNotifier.value = false;
          return [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Tapez pour rechercher un aéroport',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ];
        }

        final generation = ++_searchGeneration;
        if (mounted) _isSearchingNotifier.value = true;
        var airports = await _searchAirports(query);

        // A newer search was started — discard these stale results
        if (generation != _searchGeneration) return const [];

        // Exclude the airport already selected in the other field
        if (widget.excludeAirportId != null) {
          airports = airports
              .where((a) => a.id != widget.excludeAirportId)
              .toList();
        }

        if (mounted) _isSearchingNotifier.value = false;

        if (airports.isEmpty) {
          return [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Aucun résultat trouvé',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ];
        }

        return airports
            .map(
              (airport) => ListTile(
                leading: const Icon(Icons.flight),
                title: Text(airport.name, style: textTheme.titleMedium),
                subtitle: Text(
                  '${airport.city}, ${airport.country}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                trailing: Text(
                  '${airport.id}',
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
                onTap: () => _handleSelection(controller, airport),
              ),
            )
            .toList();
      },
    );
  }
}
