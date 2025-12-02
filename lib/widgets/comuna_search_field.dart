// lib/widgets/comuna_search_field.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ComunaSearchField extends StatefulWidget {
  final String? initialValue;
  final ValueChanged<String> onChanged;

  const ComunaSearchField({
    Key? key,
    this.initialValue,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<ComunaSearchField> createState() => _ComunaSearchFieldState();
}

class _ComunaSearchFieldState extends State<ComunaSearchField> {
  List<Map<String, String>> comunas = [];
  List<Map<String, String>> filteredComunas = [];
  final TextEditingController _displayController = TextEditingController(); // ← Para el campo principal
  final TextEditingController _searchController = TextEditingController(); // ← Para el buscador en el modal

  @override
  void initState() {
    super.initState();
    _loadComunas();
    _updateDisplayText(widget.initialValue);
  }

  // ✅ Reacciona a cambios externos (ej: al editar un registro)
  @override
  void didUpdateWidget(covariant ComunaSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      _updateDisplayText(widget.initialValue);
    }
  }

  Future<void> _loadComunas() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/comunas_chile.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      comunas = jsonList.map((e) {
        return {
          'comuna': e['comuna']?.toString() ?? '',
          'region': e['region']?.toString() ?? '',
        };
      }).toList();
      filteredComunas = List.from(comunas);
    } catch (e) {
      comunas = [];
      filteredComunas = [];
    }
  }

  void _updateDisplayText(String? value) {
    _displayController.text = value ?? '';
  }

  void _showComunaSelector() {
    _searchController.text = _displayController.text; // ← Prellenar con valor actual
    filteredComunas = List.from(comunas);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar comuna o región...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                ),
                onChanged: (value) {
                  if (comunas.isEmpty) return; // ← Evita error si no está cargada
                  setState(() {
                    filteredComunas = comunas.where((c) {
                      final comuna = c['comuna']?.toLowerCase() ?? '';
                      final region = c['region']?.toLowerCase() ?? '';
                      final query = value.toLowerCase();
                      return comuna.contains(query) || region.contains(query);
                    }).toList();
                  });
                },
              ),
              const SizedBox(height: 12),
              Expanded(
                child: filteredComunas.isEmpty
                    ? const Center(child: Text('No se encontraron resultados'))
                    : ListView.builder(
                        itemCount: filteredComunas.length,
                        itemBuilder: (context, index) {
                          if (index >= filteredComunas.length) return const SizedBox(); // ← Seguridad extra
                          final c = filteredComunas[index];
                          return ListTile(
                            title: Text(c['comuna']!, style: const TextStyle(color: Colors.black)),
                            subtitle: Text(c['region']!, style: const TextStyle(color: Colors.black54)),
                            onTap: () {
                              final selected = c['comuna']!;
                              _updateDisplayText(selected);
                              widget.onChanged(selected);
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _displayController,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Lugar de Residencia',
        hintText: 'Selecciona una comuna',
        labelStyle: const TextStyle(color: Colors.white),
        hintStyle: const TextStyle(color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFF6A66E3),
        suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.white),
      ),
      readOnly: true,
      onTap: _showComunaSelector,
    );
  }
}