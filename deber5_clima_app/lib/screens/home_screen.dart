import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/clima_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _capitalizar(String texto) {
    if (texto.isEmpty) return texto;
    return texto[0].toUpperCase() + texto.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClimaProvider>();
    final clima = provider.climaActual;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clima y Favoritos'),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Buscar ciudad',
                  prefixIcon: const Icon(Icons.location_city),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () {
                      context.read<ClimaProvider>().buscarClima(_controller.text);
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onSubmitted: (value) {
                  context.read<ClimaProvider>().buscarClima(value);
                },
              ),
              const SizedBox(height: 16),
              if (provider.cargando) const CircularProgressIndicator(),
              if (provider.mensajeError.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    provider.mensajeError,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (!provider.cargando && clima != null)
                Card(
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          clima.ciudad,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Image.network(
                          'https://openweathermap.org/img/wn/${clima.icono}@2x.png',
                          height: 90,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.cloud,
                            size: 60,
                          ),
                        ),
                        Text(
                          '${clima.temperatura.toStringAsFixed(1)} °C',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _capitalizar(clima.descripcion),
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Column(
                              children: [
                                const Icon(Icons.water_drop_outlined),
                                const SizedBox(height: 4),
                                Text('Humedad ${clima.humedad}%'),
                              ],
                            ),
                            Column(
                              children: [
                                const Icon(Icons.air),
                                const SizedBox(height: 4),
                                Text('Viento ${clima.velocidadViento} m/s'),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () {
                            context.read<ClimaProvider>().toggleFavorito(clima.ciudad);
                          },
                          icon: Icon(
                            provider.esFavorita(clima.ciudad)
                                ? Icons.star
                                : Icons.star_border,
                          ),
                          label: Text(
                            provider.esFavorita(clima.ciudad)
                                ? 'Quitar de favoritos'
                                : 'Guardar en favoritos',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Ciudades favoritas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: provider.favoritos.isEmpty
                    ? const Center(
                        child: Text('Todavía no has guardado ciudades favoritas'),
                      )
                    : ListView.separated(
                        itemCount: provider.favoritos.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final ciudad = provider.favoritos[index];
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.star, color: Colors.amber),
                              title: Text(ciudad),
                              onTap: () {
                                _controller.text = ciudad;
                                context.read<ClimaProvider>().buscarClima(ciudad);
                              },
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () {
                                  context.read<ClimaProvider>().eliminarFavorito(ciudad);
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
