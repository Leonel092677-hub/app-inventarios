import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/usuario.dart';
import '../../estado/movimientos_provider.dart';
import '../../estado/productos_provider.dart';
import '../../estado/sesion_provider.dart';
import '../../estado/tema_provider.dart';
import '../templates/lista_template.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  Future<void> _salir(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('Tendrás que volver a iniciar sesión para entrar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmado != true || !context.mounted) return;
    context.read<SesionProvider>().salir();
    if (context.mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<TemaProvider>();
    final productos = context.watch<ProductosProvider>();
    final movimientos = context.watch<MovimientosProvider>();
    final sesion = context.watch<SesionProvider>();
    final usuario = sesion.usuario;
    final texto = Theme.of(context).textTheme;
    final esquema = Theme.of(context).colorScheme;
    final esAdmin = usuario.rol == RolUsuario.admin;

    return ListaTemplate(
      titulo: 'Perfil',
      hijo: ListView(
        padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: esquema.primaryContainer,
                    child: Text(
                      _iniciales(usuario.nombre),
                      style: texto.titleMedium,
                    ),
                  ),
                  const SizedBox(width: Spacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          usuario.nombre.isEmpty ? 'Sin nombre' : usuario.nombre,
                          style: texto.titleMedium,
                        ),
                        Text(usuario.email, style: texto.bodySmall),
                        const SizedBox(height: Spacing.sm),
                        Chip(
                          avatar: Icon(
                            esAdmin
                                ? Icons.admin_panel_settings_outlined
                                : Icons.inventory_2_outlined,
                            size: 18,
                          ),
                          label: Text(usuario.rol.etiqueta),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Spacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
            child: Text(
              esAdmin
                  ? 'Puedes crear, editar y eliminar categorías y productos, '
                      'y registrar movimientos.'
                  : 'Puedes consultar todo el inventario y registrar '
                      'movimientos. El catálogo lo administra un ADMIN.',
              style: texto.bodySmall,
            ),
          ),
          const SizedBox(height: Spacing.lg),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Modo oscuro'),
                  subtitle: const Text('Cambia el tema de toda la aplicación'),
                  value: tema.esOscuro,
                  onChanged: tema.alternarOscuro,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Lista compacta'),
                  subtitle: const Text('Muestra más productos por pantalla'),
                  value: tema.listaCompacta,
                  onChanged: tema.alternarCompacta,
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Resumen de bodega', style: texto.titleSmall),
                  const SizedBox(height: Spacing.md),
                  Text('${productos.totalProductos} productos registrados'),
                  Text('${productos.totalBajos} con stock bajo'),
                  Text('${productos.totalAgotados} agotados'),
                  Text('${movimientos.total} movimientos'),
                  Text(
                    'Valor: ${formatMoneda(productos.valorInventario)}',
                  ),
                  const SizedBox(height: Spacing.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => context.push('/resumen'),
                      icon: const Icon(Icons.insights_outlined),
                      label: const Text('Ver gráficos'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Spacing.lg),
          Card(
            child: ListTile(
              leading: Icon(Icons.logout, color: esquema.error),
              title: Text(
                'Cerrar sesión',
                style: TextStyle(color: esquema.error),
              ),
              onTap: () => _salir(context),
            ),
          ),
        ],
      ),
    );
  }

  static String _iniciales(String nombre) {
    final partes =
        nombre.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) return partes.first.substring(0, 1).toUpperCase();
    return (partes.first.substring(0, 1) + partes[1].substring(0, 1))
        .toUpperCase();
  }
}
