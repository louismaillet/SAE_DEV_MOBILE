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
  static final _hint = Airport(
    (b) => b
      ..name = ''
      ..city = ''
      ..country = '',
  );

  TextEditingController? _controller;
  double _fieldWidth = 300;

  String _label(Airport a) => '${a.name} (${a.id})';

  TextEditingValue? get _initialValue {
    final airport = widget.selectedAirport;
    if (airport?.id == null) return null;
    return TextEditingValue(text: _label(airport!));
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDecoration = (widget.decoration ?? const InputDecoration())
        .copyWith(
          hintText: widget.hintText,
          prefixIcon:
              widget.decoration?.prefixIcon ??
              const Icon(Icons.search, size: 20),
        );

    return Autocomplete<Airport>(
      initialValue: _initialValue,
      displayStringForOption: (a) => a.id == null ? '' : _label(a),
      optionsBuilder: (text) async {
        final query = text.text.trim();
        if (query.isEmpty) return [_hint];

        try {
          final r = await widget.api.getAirportListResource(
            search: query,
            perPage: 6,
          );
          final list = r.data?.items?.toList() ?? [];
          return list.isEmpty ? [_hint] : list;
        } catch (e) {
          debugPrint(e.toString());
          return [_hint];
        }
      },
      onSelected: (airport) {
        if (airport.id == null) return;
        widget.onSelected(airport);
        if (widget.clearOnSelect) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _controller?.clear();
          });
        }
      },
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        _controller = controller;
        return LayoutBuilder(
          builder: (context, constraints) {
            _fieldWidth = constraints.maxWidth;
            return TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: effectiveDecoration,
            );
          },
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        final list = options.toList();
        final isHint = list.length == 1 && list.first.id == null;

        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: _fieldWidth,
              child: isHint
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _controller?.text.trim().isEmpty ?? true
                            ? 'Tapez pour rechercher un aéroport'
                            : 'Aucun résultat trouvé',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    )
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 300),
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final a = list[index];
                          return ListTile(
                            title: Text(
                              a.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${a.city}, ${a.country}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            onTap: () => onSelected(a),
                          );
                        },
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
