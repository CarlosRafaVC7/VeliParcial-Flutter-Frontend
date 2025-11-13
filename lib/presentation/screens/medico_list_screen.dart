import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/medico_provider.dart';
import '../../domain/entities/medico.dart';

class MedicoListScreen extends StatefulWidget {
  const MedicoListScreen({super.key});

  @override
  State<MedicoListScreen> createState() => _MedicoListScreenState();
}

class _MedicoListScreenState extends State<MedicoListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MedicoProvider>().loadMedicos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Médicos'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: MedicoSearchDelegate(),
              );
            },
          ),
        ],
      ),
      body: Consumer<MedicoProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.medicos.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.medicos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(provider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadMedicos(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (provider.medicos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.medical_services_outlined, size: 64),
                  const SizedBox(height: 16),
                  const Text('No hay médicos registrados'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.medicos.length,
            itemBuilder: (context, index) {
              final medico = provider.medicos[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(medico.medNombre[0]),
                  ),
                  title: Text(medico.nombreCompleto),
                  subtitle: Text('CMP: ${medico.medCmp} - ${medico.espeNombre}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showMedicoDialog(medico: medico),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMedicoDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showMedicoDialog({Medico? medico}) {
    final nombreController = TextEditingController(text: medico?.medNombre ?? '');
    final apellidosController = TextEditingController(text: medico?.medApellidos ?? '');
    final especialidadController = TextEditingController(text: medico?.espeNombre ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(medico == null ? 'Nuevo Médico' : 'Editar Médico'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (medico != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      initialValue: medico.medCmp?.toString() ?? '',
                      decoration: const InputDecoration(
                        labelText: 'CMP',
                        enabled: false,
                      ),
                      enabled: false,
                    ),
                  ),
                TextFormField(
                  controller: nombreController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty ?? true ? 'Requerido' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: apellidosController,
                  decoration: const InputDecoration(
                    labelText: 'Apellidos',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty ?? true ? 'Requerido' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: especialidadController,
                  decoration: const InputDecoration(
                    labelText: 'Especialidad',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty ?? true ? 'Requerido' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final newMedico = Medico(
                  medCmp: medico?.medCmp,
                  medNombre: nombreController.text,
                  medApellidos: apellidosController.text,
                  espeNombre: especialidadController.text,
                );

                try {
                  if (medico == null) {
                    await context.read<MedicoProvider>().createMedico(newMedico);
                  }
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.white),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                medico == null 
                                  ? '✓ Médico creado exitosamente'
                                  : '✓ Médico actualizado exitosamente',
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.error, color: Colors.white),
                            const SizedBox(width: 12),
                            Expanded(child: Text('Error: $e')),
                          ],
                        ),
                        backgroundColor: Theme.of(context).colorScheme.error,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}

// Delegado de búsqueda para Médicos
class MedicoSearchDelegate extends SearchDelegate<String> {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults(context);

  Widget _buildSearchResults(BuildContext context) {
    return Consumer<MedicoProvider>(
      builder: (context, provider, child) {
        final filteredMedicos = provider.medicos.where((m) {
          final searchLower = query.toLowerCase();
          return m.nombreCompleto.toLowerCase().contains(searchLower) ||
                 m.espeNombre.toLowerCase().contains(searchLower) ||
                 (m.medCmp?.toString().contains(query) ?? false);
        }).toList();

        if (filteredMedicos.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Theme.of(context).colorScheme.secondary),
                const SizedBox(height: 16),
                Text('No se encontraron médicos', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: filteredMedicos.length,
          itemBuilder: (context, index) {
            final medico = filteredMedicos[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(Icons.medical_services, color: Theme.of(context).colorScheme.primary),
                ),
                title: Text(medico.nombreCompleto),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(medico.espeNombre),
                    if (medico.medCmp != null) Text('CMP: ${medico.medCmp}'),
                  ],
                ),
                onTap: () => close(context, ''),
              ),
            );
          },
        );
      },
    );
  }
}
