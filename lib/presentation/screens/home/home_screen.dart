import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/home_view_model.dart';
import '../../viewmodels/equipment_view_model.dart';
import '../../viewmodels/maintenance_view_model.dart';
import '../../../data/models/category.dart';
import '../../../core/constants/app_strings.dart';
import '../equipment/equipment_list_screen.dart';

/// Pantalla principal de la aplicación.
/// Muestra las categorías de equipos en una cuadrícula de tarjetas de colores.
/// Permite agregar categorías personalizadas (FAB) y eliminarlas (pulsación larga).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar categorías al iniciar la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().cargarCategorias();
    });
  }

  /// Muestra el diálogo para agregar una nueva categoría personalizada
  Future<void> _mostrarDialogoNuevaCategoria() async {
    final controladorNombre = TextEditingController();
    final claveFormulario = GlobalKey<FormState>();
    IconData iconoSeleccionado = Icons.devices_rounded;
    Color colorSeleccionado = Colors.teal;

    final iconosDisponibles = [
      Icons.devices_rounded, Icons.router_rounded, Icons.scanner_rounded,
      Icons.monitor_rounded, Icons.speaker_rounded, Icons.phone_android_rounded,
      Icons.tablet_rounded, Icons.keyboard_rounded,
    ];
    final coloresDisponibles = [
      Colors.teal, Colors.indigo, Colors.deepOrange, Colors.pink,
      Colors.green, Colors.brown, Colors.cyan, Colors.amber,
    ];

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(AppStrings.addCategory,
              style: TextStyle(fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 300,
            child: Form(
              key: claveFormulario,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: controladorNombre,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? AppStrings.fieldRequired
                        : null,
                    decoration: InputDecoration(
                      labelText: 'Nombre de la categoría',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Ícono:',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: iconosDisponibles.map((icono) {
                      final seleccionado = iconoSeleccionado == icono;
                      return GestureDetector(
                        onTap: () => setS(() => iconoSeleccionado = icono),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: seleccionado
                                ? colorSeleccionado.withOpacity(0.2)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: seleccionado
                                  ? colorSeleccionado
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Icon(icono,
                              color: seleccionado
                                  ? colorSeleccionado
                                  : Colors.grey),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text('Color:',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: coloresDisponibles.map((color) {
                      return GestureDetector(
                        onTap: () => setS(() => colorSeleccionado = color),
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorSeleccionado == color
                                  ? Colors.black
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!claveFormulario.currentState!.validate()) return;
                final id =
                    'personalizada_${DateTime.now().millisecondsSinceEpoch}';
                final categoria = EquipmentCategory(
                  id: id,
                  name: controladorNombre.text.trim(),
                  icon: iconoSeleccionado,
                  color: colorSeleccionado,
                  isCustom: true,
                );
                if (mounted) {
                  await context
                      .read<HomeViewModel>()
                      .agregarCategoria(categoria);
                  if (mounted) Navigator.pop(ctx);
                }
              },
              child: const Text(AppStrings.save),
            ),
          ],
        ),
      ),
    );
  }

  /// Muestra un diálogo de confirmación antes de eliminar una categoría
  Future<void> _confirmarEliminarCategoria(EquipmentCategory cat) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(AppStrings.confirmDelete,
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text(
            '¿Eliminar la categoría "${cat.name}" y todos sus equipos?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(AppStrings.cancel)),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );
    if (confirmado == true && mounted) {
      await context.read<HomeViewModel>().eliminarCategoria(cat.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final oscuro =
        Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor:
          oscuro ? Colors.grey.shade900 : const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.appName,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 20)),
            Text(AppStrings.tagline,
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8))),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarDialogoNuevaCategoria,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva categoría'),
      ),
      body: Consumer<HomeViewModel>(
        builder: (_, vm, __) {
          if (vm.cargando) {
            return const Center(child: CircularProgressIndicator());
          }
          if (vm.categorias.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.devices_rounded,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(AppStrings.noCategories,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.grey.shade500, fontSize: 15)),
                ],
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.1,
            ),
            itemCount: vm.categorias.length,
            itemBuilder: (_, i) {
              final cat = vm.categorias[i];
              final cantidad = vm.cantidadEquipos[cat.id] ?? 0;
              return _TarjetaCategoria(
                categoria: cat,
                cantidad: cantidad,
                alTocar: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MultiProvider(
                        providers: [
                          ChangeNotifierProvider(
                              create: (_) => EquipmentViewModel()),
                          ChangeNotifierProvider(
                              create: (_) => MaintenanceViewModel()),
                        ],
                        child: EquipmentListScreen(categoria: cat),
                      ),
                    ),
                  ).then((_) => vm.cargarCategorias());
                },
                alMantenerPresionado: cat.isCustom
                    ? () => _confirmarEliminarCategoria(cat)
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}

/// Widget de tarjeta para cada categoría en la cuadrícula del home
class _TarjetaCategoria extends StatelessWidget {
  final EquipmentCategory categoria;
  final int cantidad;
  final VoidCallback alTocar;
  final VoidCallback? alMantenerPresionado;

  const _TarjetaCategoria({
    required this.categoria,
    required this.cantidad,
    required this.alTocar,
    this.alMantenerPresionado,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: alTocar,
      onLongPress: alMantenerPresionado,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [categoria.color, categoria.color.withOpacity(0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: categoria.color.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Stack(
          children: [
            // Círculo decorativo en la esquina superior derecha
            Positioned(
              right: -16, top: -16,
              child: Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
            ),
            // Etiqueta de categoría personalizada
            if (categoria.isCustom)
              Positioned(
                top: 8, right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Custom',
                      style:
                          TextStyle(color: Colors.white, fontSize: 9)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(categoria.icon, color: Colors.white, size: 36),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(categoria.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(
                          '$cantidad equipo${cantidad == 1 ? '' : 's'}',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
