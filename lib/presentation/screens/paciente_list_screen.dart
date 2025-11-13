import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/paciente_provider.dart';
import '../../domain/entities/paciente.dart';

class PacienteListScreen extends StatefulWidget {
  const PacienteListScreen({super.key});

  @override
  State<PacienteListScreen> createState() => _PacienteListScreenState();
}

class _PacienteListScreenState extends State<PacienteListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PacienteProvider>().loadPacientes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pacientes'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: PacienteSearchDelegate(),
              );
            },
          ),
        ],
      ),
      body: Consumer<PacienteProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.pacientes.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.pacientes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(provider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadPacientes(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (provider.pacientes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_outline, size: 64),
                  const SizedBox(height: 16),
                  const Text('No hay pacientes registrados'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.pacientes.length,
            itemBuilder: (context, index) {
              final paciente = provider.pacientes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(paciente.pacNombre[0]),
                  ),
                  title: Text(paciente.nombreCompleto),
                  subtitle: Text('DNI: ${paciente.pacDni}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showPacienteDialog(paciente: paciente),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPacienteDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showPacienteDialog({Paciente? paciente}) {
    final dniController = TextEditingController(text: paciente?.pacDni ?? '');
    final nombreController = TextEditingController(text: paciente?.pacNombre ?? '');
    final apellidoPaternoController = TextEditingController(text: paciente?.pacApellidoPaterno ?? '');
    final apellidoMaternoController = TextEditingController(text: paciente?.pacApellidoMaterno ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(paciente == null ? 'Nuevo Paciente' : 'Editar Paciente'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: dniController,
                  decoration: const InputDecoration(labelText: 'DNI'),
                  enabled: paciente == null,
                  validator: (v) => v?.isEmpty ?? true ? 'Requerido' : null,
                ),
                TextFormField(
                  controller: nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (v) => v?.isEmpty ?? true ? 'Requerido' : null,
                ),
                TextFormField(
                  controller: apellidoPaternoController,
                  decoration: const InputDecoration(labelText: 'Apellido Paterno'),
                  validator: (v) => v?.isEmpty ?? true ? 'Requerido' : null,
                ),
                TextFormField(
                  controller: apellidoMaternoController,
                  decoration: const InputDecoration(labelText: 'Apellido Materno'),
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
                final newPaciente = Paciente(
                  pacDni: dniController.text,
                  pacNombre: nombreController.text,
                  pacApellidoPaterno: apellidoPaternoController.text,
                  pacApellidoMaterno: apellidoMaternoController.text,
                );

                try {
                  if (paciente == null) {
                    await context.read<PacienteProvider>().createPaciente(newPaciente);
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
                                paciente == null 
                                  ? '✓ Paciente creado exitosamente'
                                  : '✓ Paciente actualizado exitosamente',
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

// Delegado de búsqueda para Pacientes
class PacienteSearchDelegate extends SearchDelegate<String> {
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
    return Consumer<PacienteProvider>(
      builder: (context, provider, child) {
        final filteredPacientes = provider.pacientes.where((p) {
          final searchLower = query.toLowerCase();
          return p.nombreCompleto.toLowerCase().contains(searchLower) ||
                 p.pacDni.toLowerCase().contains(searchLower);
        }).toList();

        if (filteredPacientes.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Theme.of(context).colorScheme.secondary),
                const SizedBox(height: 16),
                Text('No se encontraron pacientes', style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: filteredPacientes.length,
          itemBuilder: (context, index) {
            final paciente = filteredPacientes[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
                ),
                title: Text(paciente.nombreCompleto),
                subtitle: Text('DNI: ${paciente.pacDni}'),
                onTap: () => close(context, ''),
              ),
            );
          },
        );
      },
    );
  }
}
