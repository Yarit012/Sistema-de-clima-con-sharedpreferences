import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/clima.dart';
import '../services/clima_service.dart';

class ClimaProvider extends ChangeNotifier {
  final ClimaService _climaService = ClimaService();

  Clima? _climaActual;
  bool _cargando = false;
  String _mensajeError = '';
  List<String> _favoritos = [];

  Clima? get climaActual => _climaActual;
  bool get cargando => _cargando;
  String get mensajeError => _mensajeError;
  List<String> get favoritos => _favoritos;

  Future<void> buscarClima(String ciudad) async {
    final texto = ciudad.trim();

    if (texto.isEmpty) {
      _mensajeError = 'Ingresa una ciudad';
      _climaActual = null;
      notifyListeners();
      return;
    }

    _cargando = true;
    _mensajeError = '';
    notifyListeners();

    try {
      final data = await _climaService.obtenerClima(texto);
      _climaActual = Clima.fromJson(data);
    } catch (e) {
      _mensajeError = e.toString().replaceFirst('Exception: ', '');
      _climaActual = null;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> cargarFavoritos() async {
    final prefs = await SharedPreferences.getInstance();
    _favoritos = prefs.getStringList('favoritos') ?? [];
    notifyListeners();
  }

  bool esFavorita(String ciudad) {
    return _favoritos.contains(ciudad);
  }

  Future<void> toggleFavorito(String ciudad) async {
    final prefs = await SharedPreferences.getInstance();

    if (_favoritos.contains(ciudad)) {
      _favoritos.remove(ciudad);
    } else {
      _favoritos.add(ciudad);
    }

    await prefs.setStringList('favoritos', _favoritos);
    notifyListeners();
  }

  Future<void> eliminarFavorito(String ciudad) async {
    final prefs = await SharedPreferences.getInstance();
    _favoritos.remove(ciudad);
    await prefs.setStringList('favoritos', _favoritos);
    notifyListeners();
  }
}
