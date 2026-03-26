import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';

class AirportSearchField extends StatefulWidget {
  final AirportsApi api;
  final ValueChanged<Airport> onSelected;
  final String hintText;
  final bool clearOnSelect;
  final Airport? selectedAirport;
  final InputDecoration? decoration;

  const AirportSearchField({
    super.key,
    required this.api,
    required this.onSelected,
    this.hintText = 'Rechercher un aéroport',
    this.clearOnSelect = false,
    this.selectedAirport,
    this.decoration,
  });

  @override
  State<AirportSearchField> createState() => _AirportSearchFieldState();
}

class _AirportSearchFieldState extends State<AirportSearchField> {
  String _displayLabel(Airport? airport) {
    if (airport?.id == null) return '';
    return '${airport!.name} (${airport.id})';
  }

  Future<void> _openSearch() async {
    final result = await showSearch<Airport?>(
      context: context,
      useRootNavigator: true,
      delegate: _AirportSearchDelegate(
        api: widget.api,
        hintText: widget.hintText,
        initialQuery: _displayLabel(widget.selectedAirport),
      ),
    );

    if (!mounted || result == null) return;
    widget.onSelected(result);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final effectiveDecoration = (widget.decoration ?? const InputDecoration())
        .copyWith(
          hintText: widget.hintText,
          prefixIcon:
              widget.decoration?.prefixIcon ??
              const Icon(Icons.search, size: 20),
        );

    final value = widget.clearOnSelect
        ? ''
        : _displayLabel(widget.selectedAirport);
    final hasValue = value.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: _openSearch,
        child: InputDecorator(
          isEmpty: !hasValue,
          decoration: effectiveDecoration,
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: hasValue
                ? textTheme.bodyLarge
                : textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
          ),
        ),
      ),
    );
  }
}

class _AirportSearchDelegate extends SearchDelegate<Airport?> {
  _AirportSearchDelegate({
    required this.api,
    required this.hintText,
    required String initialQuery,
  }) {
    query = initialQuery;
  }

  final AirportsApi api;
  final String hintText;

  Future<List<Airport>> _searchAirports(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return const [];

    try {
      final response = await api.getAirportListResource(
        search: trimmed,
        perPage: 20,
      );
      return response.data?.items?.toList() ?? const [];
    } catch (e) {
      debugPrint(e.toString());
      return const [];
    }
  }

  String _displayLabel(Airport airport) => '${airport.name} (${airport.id})';

  @override
  String? get searchFieldLabel => hintText;

  @override
  ThemeData appBarTheme(BuildContext context) {
    final theme = Theme.of(context);
    return theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(centerTitle: false),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          onPressed: () => query = '',
          icon: const Icon(Icons.close),
          tooltip: 'Effacer',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => close(context, null),
      icon: const Icon(Icons.arrow_back),
      tooltip: 'Retour',
    );
  }

  @override
  Widget buildResults(BuildContext context) => _AirportResultsList(
    future: _searchAirports(query),
    query: query,
    onSelected: (airport) => close(context, airport),
    displayLabel: _displayLabel,
  );

  @override
  Widget buildSuggestions(BuildContext context) => _AirportResultsList(
    future: _searchAirports(query),
    query: query,
    onSelected: (airport) => close(context, airport),
    displayLabel: _displayLabel,
  );
}

class _AirportResultsList extends StatelessWidget {
  const _AirportResultsList({
    required this.future,
    required this.query,
    required this.onSelected,
    required this.displayLabel,
  });

  final Future<List<Airport>> future;
  final String query;
  final ValueChanged<Airport> onSelected;
  final String Function(Airport airport) displayLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (query.trim().isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Tapez pour rechercher un aéroport',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return FutureBuilder<List<Airport>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final airports = snapshot.data ?? const <Airport>[];

        if (airports.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Aucun résultat trouvé',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }

        return ListView.builder(
          itemCount: airports.length,
          itemBuilder: (context, index) {
            final airport = airports[index];
            return ListTile(
              leading: const Icon(Icons.flight),
              title: Text(airport.name, style: textTheme.titleMedium),
              subtitle: Text(
                '${airport.city}, ${airport.country}',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: Text(
                displayLabel(airport),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
              onTap: () => onSelected(airport),
            );
          },
        );
      },
    );
  }
}
