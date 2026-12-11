import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../estado/categorias_provider.dart';
import '../../estado/productos_provider.dart';
import '../../estado/sesion_provider.dart';
import '../molecules/app_snack_bar.dart';
import '../molecules/search_field.dart';
import '../organisms/estado_view.dart';
import '../templates/lista_template.dart';

/// Tabla maestra del catálogo. Solo el ADMIN ve los botones de crear,
/// editar y eliminar; el BODEGUERO entra y consulta.
class CategoriasPage extends StatelessWidget {
  const CategoriasPage({super.key});

  Future<void> _confirmarBorrado(
    BuildContext context,
    String id,
    String nombre,
  ) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Eliminar categoría'),
        content: Text('¿Seguro que quieres eliminar «$nombre»?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado != true || !context.mounted) return;

    final error = await context.read<CategoriasProvider>().eliminar(id);
    if (!context.mounted) return;

    showAppSnackBar(
      context,
      // Si la categoría tiene productos, la API responde 409 y este es
      // su mensaje: «No se puede eliminar: tiene productos».
      error ?? 'Categoría eliminada.',
      esError: error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final categorias = context.watch<CategoriasProvider>();
    final productos = context.watch<ProductosProvider>();
    final puedeEditar = context.watch<SesionProvider>().puedeEditarCatalogo;
    final visibles = categorias.visibles;

    return ListaTemplate(
      titulo: 'Categorías',
      fab: puedeEditar
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/categorias/nueva'),
              icon: const Icon(Icons.add),
              label: const Text('Nueva'),
            )
          : null,
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: Spacing.md),
          SearchField(
            valor: categorias.busqueda,
            onChanged: categorias.buscar,
            sugerencia: 'Buscar categoría',
          ),
          const SizedBox(height: Spacing.md),
          Expanded(
            child: switch (categorias) {
              CategoriasProvider(cargando: true) =>
                const Center(child: CircularProgressIndicator()),
              CategoriasProvider(error: final e?) => EstadoView.error(
                  detalle: e,
                ),
              _ when visibles.isEmpty => EstadoView.vacio(
                  titulo: 'Sin categorías',
                  detalle: categorias.busqueda.isEmpty
                      ? 'Crea la primera para poder clasificar productos.'
                      : 'Ninguna categoría coincide con la búsqueda.',
                ),
              _ => ListView.separated(
                  itemCount: visibles.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final c = visibles[i];
                    final cuantos = productos.todos
                        .where((p) => p.categoriaId == c.id)
                        .length;

                    return ListTile(
                      leading: const Icon(Icons.sell_outlined),
                      title: Text(c.nombre),
                      subtitle: Text(
                        cuantos == 1
                            ? '1 producto'
                            : '$cuantos productos',
                      ),
                      trailing: puedeEditar
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Editar',
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () =>
                                      context.push('/categorias/${c.id}'),
                                ),
                                IconButton(
                                  tooltip: 'Eliminar',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _confirmarBorrado(
                                    context,
                                    c.id,
                                    c.nombre,
                                  ),
                                ),
                              ],
                            )
                          : null,
                    );
                  },
                ),
            },
          ),
        ],
      ),
    );
  }
}
