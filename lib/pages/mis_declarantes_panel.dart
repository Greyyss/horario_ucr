import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';

import '../models/declaration.dart';
import '../services/declaration_service.dart';
import '../theme/ucr_colors.dart';
import 'declaration_views.dart';
import 'timeline_page.dart';

String _text(Map<String, dynamic> data, String key) {
  final value = data[key];
  return value is String ? value.trim() : '';
}

String _fold(String value) {
  var text = value.toLowerCase();
  const accents = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
  };
  for (final entry in accents.entries) {
    text = text.replaceAll(entry.key, entry.value);
  }
  return text;
}

class MisDeclarantesPanel extends StatefulWidget {
  const MisDeclarantesPanel({
    super.key,
    required this.onCreate,
    required this.onRegister,
  });

  final Future<void> Function(String uid, String name) onCreate;
  final Future<void> Function() onRegister;

  @override
  State<MisDeclarantesPanel> createState() => _MisDeclarantesPanelState();
}

class _MisDeclarantesPanelState extends State<MisDeclarantesPanel> {
  late Future<List<Map<String, dynamic>>> _future = _load();
  final _search = TextEditingController();

  Future<List<Map<String, dynamic>>> _load() async {
    final result = await FirebaseFunctions.instanceFor(region: 'us-east1')
        .httpsCallable('listarMisDeclarantes')
        .call();

    final users = (result.data as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();

    users.sort(
        (a, b) => _fold(_text(a, 'name')).compareTo(_fold(_text(b, 'name'))));

    return users;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() => _future = _load());
  }

  Future<void> _action(
    String action,
    Map<String, dynamic> user,
  ) async {
    final name = _text(user, 'name');
    final uid = _text(user, 'uid');

    if (action == 'create') {
      await widget.onCreate(uid, name);
    } else if (action == 'declarations') {
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => _PersonDeclarations(uid: uid, name: name),
        ),
      );
    } else {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Datos del declarante'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final field in const {
                    'name': 'Nombre completo',
                    'identification': 'Cédula',
                    'email': 'Correo electrónico',
                    'phone': 'Teléfono',
                    'unit': 'Unidad',
                  }.entries) ...[
                    Text(
                      field.value,
                      style: const TextStyle(
                        color: UcrColors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      _text(user, field.key).isEmpty
                          ? 'Sin registrar'
                          : _text(user, field.key),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      );
    }
  }

  Widget _actions(Map<String, dynamic> user) => PopupMenuButton<String>(
        tooltip: 'Acciones de ' + _text(user, 'name'),
        onSelected: (action) async => _action(action, user),
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: 'details',
            child: ListTile(
              dense: true,
              leading: Icon(Icons.person_outline),
              title: Text('Ver datos'),
            ),
          ),
          PopupMenuItem(
            value: 'create',
            child: ListTile(
              dense: true,
              leading: Icon(Icons.note_add_outlined),
              title: Text('Crear nombramiento'),
            ),
          ),
          PopupMenuItem(
            value: 'declarations',
            child: ListTile(
              dense: true,
              leading: Icon(Icons.folder_open_outlined),
              title: Text('Ver declaraciones'),
            ),
          ),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            border: Border.all(color: UcrColors.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Acciones',
                style: TextStyle(
                  color: UcrColors.blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 6),
              Icon(Icons.expand_more, color: UcrColors.blue, size: 19),
            ],
          ),
        ),
      );

  Widget _identity(Map<String, dynamic> user) {
    final name = _text(user, 'name');

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF3FC),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.person_outline, color: UcrColors.blue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            name.isEmpty ? 'Sin nombre' : name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: UcrColors.text,
            ),
          ),
        ),
      ],
    );
  }

  Widget _cell(
    Map<String, dynamic> user,
    String field,
    double width,
  ) =>
      SizedBox(
        width: width,
        child: Text(
          _text(user, field).isEmpty ? 'Sin registrar' : _text(user, field),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      );

  Widget _table(List<Map<String, dynamic>> users) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              showCheckboxColumn: false,
              headingRowHeight: 48,
              dataRowMinHeight: 76,
              dataRowMaxHeight: 88,
              horizontalMargin: 20,
              columnSpacing: 18,
              headingRowColor: const WidgetStatePropertyAll(Color(0xFFF0F6FC)),
              columns: const [
                DataColumn(label: Text('DECLARANTE')),
                DataColumn(label: Text('CÉDULA')),
                DataColumn(label: Text('CORREO')),
                DataColumn(label: Text('UNIDAD')),
                DataColumn(label: Text('ACCIONES')),
              ],
              rows: [
                for (final user in users)
                  DataRow(cells: [
                    DataCell(SizedBox(width: 250, child: _identity(user))),
                    DataCell(_cell(user, 'identification', 100)),
                    DataCell(_cell(user, 'email', 220)),
                    DataCell(_cell(user, 'unit', 170)),
                    DataCell(_actions(user)),
                  ]),
              ],
            ),
          ),
        ),
      );

  Widget _cards(List<Map<String, dynamic>> users) => Column(
        children: [
          for (final user in users)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: UcrColors.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _identity(user),
                  const SizedBox(height: 12),
                  for (final key in ['identification', 'email', 'unit'])
                    if (_text(user, key).isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text(_text(user, key)),
                      ),
                  const SizedBox(height: 10),
                  _actions(user),
                ],
              ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: UcrColors.background,
        appBar: AppBar(
          title: const Text('Mis declarantes'),
          backgroundColor: UcrColors.blue,
          foregroundColor: Colors.white,
        ),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (context, snapshot) {
            final users = snapshot.data ?? <Map<String, dynamic>>[];
            final query = _fold(_search.text.trim());
            final visible = users.where((user) {
              final text = [
                for (final key in ['name', 'identification', 'email', 'unit'])
                  _text(user, key),
              ].join(' ');
              return _fold(text).contains(query);
            }).toList();

            final loading = snapshot.connectionState == ConnectionState.waiting;

            return ListView(
              padding: EdgeInsets.all(
                MediaQuery.sizeOf(context).width < 600 ? 16 : 28,
              ),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Gestión de declarantes',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w700,
                            color: UcrColors.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Consultá sus datos, creá nombramientos y revisá sus declaraciones.',
                        ),
                        const SizedBox(height: 22),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            Chip(
                              avatar:
                                  const Icon(Icons.groups_outlined, size: 20),
                              label: Text(
                                loading
                                    ? 'Cargando…'
                                    : '${users.length} declarantes asignados',
                              ),
                            ),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: loading ? null : _refresh,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Actualizar'),
                                ),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: UcrColors.blue,
                                  ),
                                  onPressed: () async {
                                    await widget.onRegister();
                                    _refresh();
                                  },
                                  icon: const Icon(Icons.person_add_alt_1),
                                  label: const Text('Registrar declarante'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: UcrColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(20),
                                child: TextField(
                                  controller: _search,
                                  decoration: InputDecoration(
                                    hintText:
                                        'Buscar por nombre, cédula, correo o unidad',
                                    prefixIcon: const Icon(Icons.search),
                                    suffixIcon: _search.text.isEmpty
                                        ? null
                                        : IconButton(
                                            tooltip: 'Limpiar búsqueda',
                                            icon: const Icon(Icons.close),
                                            onPressed: () =>
                                                setState(_search.clear),
                                          ),
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              if (loading)
                                const Padding(
                                  padding: EdgeInsets.all(40),
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                )
                              else if (snapshot.hasError)
                                Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Column(
                                    children: [
                                      const Text(
                                        'No se pudieron cargar los declarantes.',
                                      ),
                                      TextButton(
                                        onPressed: _refresh,
                                        child: const Text('Reintentar'),
                                      ),
                                    ],
                                  ),
                                )
                              else if (visible.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.all(40),
                                  child: Text(
                                    users.isEmpty
                                        ? 'Todavía no tenés declarantes asignados.'
                                        : 'No hay resultados para esta búsqueda.',
                                    textAlign: TextAlign.center,
                                  ),
                                )
                              else
                                LayoutBuilder(
                                  builder: (context, constraints) =>
                                      constraints.maxWidth < 950
                                          ? _cards(visible)
                                          : _table(visible),
                                ),
                              if (!loading &&
                                  !snapshot.hasError &&
                                  users.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    'Mostrando ${visible.length} de ${users.length} declarantes',
                                    style: const TextStyle(
                                      color: Color(0xFF60758A),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
}

class _PersonDeclarations extends StatefulWidget {
  const _PersonDeclarations({required this.uid, required this.name});

  final String uid;
  final String name;

  @override
  State<_PersonDeclarations> createState() => _PersonDeclarationsState();
}

class _PersonDeclarationsState extends State<_PersonDeclarations> {
  late final _stream = DeclarationService().watchAssigned();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: UcrColors.background,
        appBar: AppBar(
          title: const Text('Declaraciones del declarante'),
          backgroundColor: UcrColors.blue,
          foregroundColor: Colors.white,
        ),
        body: StreamBuilder<List<Declaration>>(
          stream: _stream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text('No se pudieron consultar las declaraciones.'),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final declarations =
                snapshot.data!.where((d) => d.ownerId == widget.uid).toList();

            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  widget.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: UcrColors.text,
                  ),
                ),
                const SizedBox(height: 20),
                if (declarations.isEmpty)
                  const Text(
                    'Esta persona todavía no tiene declaraciones asociadas a vos.',
                  ),
                for (final d in declarations)
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.description_outlined,
                        color: UcrColors.blue,
                      ),
                      title: Text('${d.periodId} · Versión ${d.version}'),
                      subtitle: Text(const {
                            'BORRADOR': 'Borrador',
                            'VALIDADA': 'Validada',
                            'PENDIENTE_FIRMA_DECLARANTE':
                                'Pendiente de firma del declarante',
                            'PENDIENTE_FIRMA_SUPERIOR':
                                'Pendiente de revisión del superior',
                            'ENVIADA_A_RRHH': 'Enviada a RRHH',
                            'RECIBIDA_RRHH': 'Recibida por RRHH',
                            'DEVUELTA': 'Devuelta para corrección',
                            'FINALIZADA': 'Finalizada',
                            'ANULADA': 'Anulada',
                          }[d.status] ??
                          d.status.replaceAll('_', ' ')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DeclarationDetailPage(
                            id: d.id,
                            actionsBuilder: (current) => Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                OutlinedButton.icon(
                                  icon: const Icon(Icons.history),
                                  label: const Text('Ver historial'),
                                  onPressed: () => Navigator.push<void>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          TimelinePage(id: current.id),
                                    ),
                                  ),
                                ),
                                if (current.status == 'FINALIZADA')
                                  OutlinedButton.icon(
                                    icon: const Icon(
                                      Icons.picture_as_pdf_outlined,
                                    ),
                                    label: const Text('Abrir PDF archivado'),
                                    onPressed: () async {
                                      try {
                                        await DeclarationService()
                                            .openArchivedPdf(current);
                                      } catch (_) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'No se pudo abrir el PDF archivado.',
                                              ),
                                            ),
                                          );
                                        }
                                      }
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
}
