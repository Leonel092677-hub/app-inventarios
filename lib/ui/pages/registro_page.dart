import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../estado/sesion_provider.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../molecules/app_snack_bar.dart';

/// Alta de cuenta. La API decide el rol: toda cuenta nueva es BODEGUERO,
/// y por eso la pantalla lo dice antes de que el usuario se registre.
class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  var _oculta = true;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  Future<void> _crear() async {
    if (!(_form.currentState?.validate() ?? false)) return;

    final sesion = context.read<SesionProvider>();
    final listo = await sesion.registrarse(
      _nombre.text.trim(),
      _correo.text.trim(),
      _clave.text,
    );

    if (!mounted || !listo) return;
    showAppSnackBar(context, 'Cuenta creada. Tu rol es BODEGUERO.');
    context.go('/productos');
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final esquema = Theme.of(context).colorScheme;
    final sesion = context.watch<SesionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(Spacing.lg),
                children: [
                  Container(
                    padding: const EdgeInsets.all(Spacing.md),
                    decoration: BoxDecoration(
                      color: esquema.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline),
                        const SizedBox(width: Spacing.sm),
                        Expanded(
                          child: Text(
                            'Tu rol será BODEGUERO: podrás consultar todo y '
                            'registrar movimientos.',
                            style: texto.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Spacing.lg),
                  AppTextField(
                    controlador: _nombre,
                    etiqueta: 'Nombre',
                    capitalizacion: TextCapitalization.words,
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? 'Escribe tu nombre'
                        : null,
                  ),
                  const SizedBox(height: Spacing.md),
                  AppTextField(
                    controlador: _correo,
                    etiqueta: 'Correo',
                    teclado: TextInputType.emailAddress,
                    validator: (v) {
                      final t = (v ?? '').trim();
                      if (t.isEmpty) return 'Escribe tu correo';
                      if (!t.contains('@')) return 'Falta el arroba';
                      return null;
                    },
                  ),
                  const SizedBox(height: Spacing.md),
                  TextFormField(
                    controller: _clave,
                    obscureText: _oculta,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      helperText: 'Al menos 8 caracteres',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _oculta
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(() => _oculta = !_oculta),
                      ),
                    ),
                    validator: (v) => (v ?? '').length < 8
                        ? 'Usa al menos 8 caracteres'
                        : null,
                  ),
                  if (sesion.error != null) ...[
                    const SizedBox(height: Spacing.md),
                    Text(
                      sesion.error!,
                      style: texto.bodySmall?.copyWith(color: esquema.error),
                    ),
                  ],
                  const SizedBox(height: Spacing.xl),
                  AppButton(
                    texto: 'Crear cuenta',
                    cargando: sesion.cargando,
                    onPressed: _crear,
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
