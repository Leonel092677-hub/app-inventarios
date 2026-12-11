import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../data/models/categoria.dart';
import '../../estado/categorias_provider.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../molecules/app_snack_bar.dart';

/// Alta y edición de una categoría. Con [categoriaId] edita; sin él crea.
class CategoriaFormPage extends StatefulWidget {
  const CategoriaFormPage({super.key, this.categoriaId});

  final String? categoriaId;

  @override
  State<CategoriaFormPage> createState() => _CategoriaFormPageState();
}

class _CategoriaFormPageState extends State<CategoriaFormPage> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  var _guardando = false;

  bool get _esEdicion => widget.categoriaId != null;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      final c = context.read<CategoriasProvider>().porId(widget.categoriaId!);
      if (c != null) _nombre.text = c.nombre;
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!(_form.currentState?.validate() ?? false)) return;

    setState(() => _guardando = true);

    final error = await context.read<CategoriasProvider>().guardar(
          Categoria(
            id: widget.categoriaId ?? '',
            nombre: _nombre.text.trim(),
          ),
        );

    if (!mounted) return;
    setState(() => _guardando = false);

    if (error != null) {
      // Un nombre repetido devuelve 409 y se muestra tal cual.
      showAppSnackBar(context, error, esError: true);
      return;
    }

    showAppSnackBar(
      context,
      _esEdicion ? 'Categoría actualizada.' : 'Categoría creada.',
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar categoría' : 'Nueva categoría'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(Spacing.lg),
                children: [
                  AppTextField(
                    controlador: _nombre,
                    etiqueta: 'Nombre',
                    ayuda: 'Por ejemplo: Herramientas, Cables, Seguridad',
                    capitalizacion: TextCapitalization.sentences,
                    validator: (v) {
                      final t = (v ?? '').trim();
                      if (t.isEmpty) return 'Escribe un nombre';
                      if (t.length < 3) return 'Usa al menos 3 letras';
                      return null;
                    },
                  ),
                  const SizedBox(height: Spacing.xl),
                  AppButton(
                    texto: _esEdicion ? 'Guardar cambios' : 'Crear categoría',
                    cargando: _guardando,
                    onPressed: _guardar,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
