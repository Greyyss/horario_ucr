import 'package:flutter/material.dart';

Future<void> showRoleHelp(
  BuildContext context, {
  required String role,
}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _RoleHelpDialog(role: role),
    );

const _roles = {
  'declarante': 'Declarante',
  'superior': 'Superior jerárquico',
  'rrhh': 'Recursos Humanos',
  'admin': 'Administrador',
};

const Map<String, List<(String, IconData, String)>> _guides = {
  'declarante': [
    (
      'Inicio',
      Icons.home_outlined,
      'Consultá el resumen de tus declaraciones y usá los accesos principales para continuar tus trámites.',
    ),
    (
      'Nueva declaración y nombramientos',
      Icons.note_add_outlined,
      'Seleccioná el nombramiento enviado por tu superior. En cargos docentes, completá las horas de consulta y preparación de los cursos asignados. Los datos y las horas de contacto fijados por el superior se conservan. En coordinaciones y proyectos, el horario asignado también se conserva.\n\nSi trabajás en otra institución, agregá esa información mediante la opción correspondiente. Revisá el total de horas y guardá el borrador.',
    ),
    (
      'Mis declaraciones: validar y corregir',
      Icons.description_outlined,
      'Buscá tus declaraciones y filtrá por estado. En un borrador podés editar la información permitida y pulsar Validar para comprobar el horario. La vista previa de un borrador sirve para revisar los datos.\n\nSi una declaración fue devuelta, consultá el motivo y usá Crear nueva versión para corregirla. La nueva versión requiere nuevamente las firmas.',
    ),
    (
      'Firma digital y envío al superior',
      Icons.draw_outlined,
      'Después de validar, descargá el PDF para firmar. Firmalo con tu certificado digital mediante una herramienta de firma y subí el PDF firmado, sin modificar su contenido.\n\nCuando el sistema confirme la verificación, usá Enviar al superior. Descargar el archivo o subirlo no sustituye el botón de envío.',
    ),
    (
      'Seguimiento, historial y PDF final',
      Icons.history,
      'En Seguimiento o Historial podés consultar los movimientos de cada declaración. Cuando esté finalizada, Abrir PDF archivado permite consultar el documento conservado con sus firmas.',
    ),
    (
      'Perfil, contraseña y cierre de sesión',
      Icons.manage_accounts_outlined,
      'Desde el menú de tu usuario podés consultar tu perfil y las opciones de cuenta disponibles. Para cambiar la contraseña, solicitá el enlace y revisá tu correo. Al terminar, usá Cerrar sesión, especialmente en equipos compartidos.',
    ),
  ],
  'superior': [
    (
      'Mis declarantes y menú Acciones',
      Icons.groups_outlined,
      'Consultá las personas asignadas a vos. Buscá por nombre, cédula, correo o unidad. En Acciones podés usar Ver datos, Crear nombramiento y Ver declaraciones. Actualizar vuelve a consultar la lista.\n\nEn teléfonos, la información se presenta como tarjetas con el mismo menú.',
    ),
    (
      'Registrar declarante',
      Icons.person_add_alt_1,
      'Ingresá la cédula y esperá la consulta del padrón. Revisá el nombre, completá correo, teléfono y unidad, y registrá la cuenta. La persona queda asignada automáticamente a vos como superior y recibe el correo de bienvenida.\n\nSi no aparece en Mis declarantes, pulsá Actualizar.',
    ),
    (
      'Nueva declaración o Crear nombramiento',
      Icons.note_add_outlined,
      'Seleccioná el declarante, período, cargo, jornada y vigencia. Para docencia, indicá los cursos y bloques de contacto. Para coordinaciones y proyectos, fijá el horario de la actividad hasta completar la jornada.\n\nRevisá el horario semanal y pulsá Enviar al declarante. Esa persona completará las horas que le correspondan.',
    ),
    (
      'Revisar, firmar y enviar a RRHH',
      Icons.draw_outlined,
      'En Declaraciones consultá los trámites enviados por tus declarantes. Cuando una declaración esté pendiente de tu revisión, revisá el documento firmado por la persona declarante.\n\nDescargá ese PDF, agregá tu firma digital sin eliminar la primera, y subí el archivo. Con ambas firmas verificadas, aceptá y enviá a Recursos Humanos.',
    ),
    (
      'Devolver para corrección',
      Icons.assignment_return_outlined,
      'Si encontrás errores durante la revisión, usá Devolver e indicá un motivo claro. La persona declarante debe crear una nueva versión, corregirla y volver a completar las firmas correspondientes.',
    ),
    (
      'Seguimiento, historial y cuenta',
      Icons.history,
      'Usá Seguimiento o Historial para consultar los movimientos. Los botones disponibles cambian según el estado del trámite. Los PDFs finalizados se consultan mediante Abrir PDF archivado.\n\nLas opciones de perfil y contraseña están en el menú de usuario. Al terminar, usá Cerrar sesión.',
    ),
  ],
  'rrhh': [
    (
      'Declaraciones y filtros',
      Icons.folder_open_outlined,
      'Consultá las declaraciones y usá la búsqueda y el filtro de estado para encontrar el trámite que necesitás. Abrí el detalle para revisar los datos y el documento correspondiente.',
    ),
    (
      'Recibir una declaración',
      Icons.move_to_inbox_outlined,
      'Cuando una declaración esté Enviada a RRHH, revisá el PDF con las dos firmas digitales verificadas y usá Recibir. El trámite pasa a Recibida por RRHH.',
    ),
    (
      'Finalizar el trámite',
      Icons.task_alt,
      'Después de recibir y revisar la declaración, usá Finalizar para cerrar el trámite. La información declarada y las firmas se conservan; esta acción no sirve para editar el horario.',
    ),
    (
      'Consultar PDFs históricos',
      Icons.picture_as_pdf_outlined,
      'En las declaraciones finalizadas, usá Abrir PDF archivado. Se consulta el documento conservado, incluso si posteriormente se eliminó la cuenta del declarante o del superior.',
    ),
    (
      'Seguimiento e historial',
      Icons.history,
      'Consultá las fechas, estados y movimientos desde Seguimiento o Historial. Si el documento requiere una corrección del contenido, coordiná con el superior el procedimiento que corresponda.',
    ),
    (
      'Cuenta y contraseña',
      Icons.manage_accounts_outlined,
      'Las opciones de cuenta están en el menú de usuario. Para cambiar la contraseña, solicitá el enlace y revisá tu correo. Usá Cerrar sesión al terminar.',
    ),
  ],
  'admin': [
    (
      'Usuarios: búsqueda y selección',
      Icons.manage_search,
      'En la pestaña Usuarios buscá por nombre o correo, filtrá por rol y seleccioná una persona para consultar las opciones de su perfil.',
    ),
    (
      'Crear usuario',
      Icons.person_add_alt_1,
      'Ingresá la cédula y esperá la consulta del padrón. Completá correo, teléfono, unidad y rol. Si elegís Declarante, seleccioná también su superior. Al crear la cuenta se solicita el correo de bienvenida para establecer la contraseña y realizar el primer acceso.',
    ),
    (
      'Cambiar rol o asignar superior',
      Icons.supervisor_account_outlined,
      'Seleccioná la cuenta, elegí el rol o el superior que corresponda y pulsá Guardar cambios. El superior asignado debe tener el rol Superior. Los cambios de perfil no modifican por sí solos las declaraciones históricas.',
    ),
    (
      'Renovar invitación de acceso',
      Icons.mark_email_unread_outlined,
      'Las cuentas nuevas deben establecer su contraseña y completar el primer ingreso dentro de diez días. En una cuenta con acceso inicial pendiente, usá Renovar invitación y reenviar bienvenida.\n\nSe concede un nuevo plazo y se solicita un nuevo correo. Una cuenta activada deja de estar sujeta a este plazo inicial. Las cuentas anteriores conservan su acceso.',
    ),
    (
      'Eliminar perfil',
      Icons.person_remove_outlined,
      'Revisá la cuenta seleccionada antes de confirmar Eliminar perfil. Se elimina su cuenta y perfil, pero las declaraciones, historial y PDFs firmados se conservan.\n\nSi eliminás un superior, sus declarantes quedan sin superior y debés reasignarlos. Administración gestiona las cuentas; la consulta de declaraciones corresponde a los roles autorizados para ese trámite.',
    ),
    (
      'Períodos y cierre de sesión',
      Icons.date_range_outlined,
      'En Períodos podés crear y habilitar o deshabilitar los períodos disponibles. Usá identificadores como 2027-I, 2027-II o 2027-III.\n\nAl terminar la gestión, pulsá Cerrar sesión.',
    ),
  ],
};

String _normalize(String value) {
  var text = value.toLowerCase();
  const accents = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
  };
  for (final item in accents.entries) {
    text = text.replaceAll(item.key, item.value);
  }
  return text;
}

class _RoleHelpDialog extends StatefulWidget {
  const _RoleHelpDialog({required this.role});

  final String role;

  @override
  State<_RoleHelpDialog> createState() => _RoleHelpDialogState();
}

class _RoleHelpDialogState extends State<_RoleHelpDialog> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF005A91);
    final topics = _guides[widget.role] ?? <(String, IconData, String)>[];
    final query = _normalize(_search.text.trim());

    final visible = topics.where((item) {
      return _normalize(item.$1 + ' ' + item.$3).contains(query);
    }).toList();

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 720,
        height: (MediaQuery.sizeOf(context).height * 0.82)
            .clamp(200.0, 720.0)
            .toDouble(),
        child: Column(
          children: [
            Container(
              color: blue,
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
              child: Row(
                children: [
                  const Icon(Icons.help_outline, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ayuda · DeclaraUCR',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _roles[widget.role] ?? 'Guía de uso',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar ayuda',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  labelText: 'Buscar una acción',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar búsqueda',
                          onPressed: () => setState(_search.clear),
                          icon: const Icon(Icons.close),
                        ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          topics.isEmpty
                              ? 'No hay una guía disponible para este perfil.'
                              : 'No se encontraron acciones para esta búsqueda.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: visible.length,
                      itemBuilder: (context, index) {
                        final item = visible[index];

                        return ExpansionTile(
                          key: ValueKey((widget.role, query, item.$1)),
                          initiallyExpanded: query.isNotEmpty || index == 0,
                          leading: Icon(item.$2, color: blue),
                          title: Text(
                            item.$1,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          expandedCrossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: SelectableText(
                                item.$3,
                                style: const TextStyle(height: 1.55),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Entendido'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
