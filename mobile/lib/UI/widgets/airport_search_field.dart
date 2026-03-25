import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';

class AirportSearchField extends StatefulWidget {
  final AirportsApi api;
  final ValueChanged<Airport> onSelected;
  final String hintText;
  final bool clearOnSelect;

  const AirportSearchField({
    super.key,
    required this.api,
    required this.onSelected,
    this.hintText = 'Rechercher un aéroport',
    this.clearOnSelect = false,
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

  @override
  Widget build(BuildContext context) {
    return Autocomplete<Airport>(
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
              decoration: InputDecoration(
                hintText: widget.hintText,
                prefixIcon: const Icon(Icons.search, size: 20),
                border: const OutlineInputBorder(),
              ),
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
