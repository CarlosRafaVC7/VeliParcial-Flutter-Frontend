import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/historia_clinica_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/info_row.dart';
import '../widgets/section_card.dart';
import '../widgets/responsive_layout.dart';
import 'historia_clinica_form_screen.dart';
import 'paciente_list_screen.dart';
import 'medico_list_screen.dart';

class HistoriaClinicaListScreen extends StatefulWidget {
  const HistoriaClinicaListScreen({super.key});

  @override
  State<HistoriaClinicaListScreen> createState() => _HistoriaClinicaListScreenState();
}

class _HistoriaClinicaListScreenState extends State<HistoriaClinicaListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoriaClinicaProvider>().loadHistorias();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historias Clínicas'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: HistoriaClinicaSearchDelegate(),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.medical_services,
                    size: 48,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Sistema de Historias Clínicas',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.medical_information),
              title: const Text('Historias Clínicas'),
              selected: true,
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Pacientes'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PacienteListScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.medical_services),
              title: const Text('Médicos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MedicoListScreen()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.brightness_6),
              title: const Text('Cambiar Tema'),
              trailing: Consumer<ThemeProvider>(
                builder: (context, themeProvider, _) {
                  return Switch(
                    value: themeProvider.themeMode == ThemeMode.dark,
                    onChanged: (isDark) {
                      themeProvider.toggleTheme();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      body: Consumer<HistoriaClinicaProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.historias.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.historias.isEmpty) {
            return ErrorState(
              title: 'Error al cargar datos',
              message: provider.error!,
              onRetry: () => provider.loadHistorias(),
            );
          }

          if (provider.historias.isEmpty) {
            return EmptyState(
              icon: Icons.medical_information_outlined,
              title: 'No hay historias clínicas',
              message: 'Comienza agregando una nueva historia clínica',
              actionLabel: 'Agregar Historia',
              onAction: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoriaClinicaFormScreen(),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadHistorias(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.historias.length,
              itemBuilder: (context, index) {
                final historia = provider.historias[index];
                final dateFormat = DateFormat('dd/MM/yyyy');
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        Icons.medical_information,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(
                      historia.paciente.nombreCompleto,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.medical_services,
                              size: 16,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                historia.medico.nombreCompleto,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                dateFormat.format(DateTime.parse(historia.histFechaAtencion)),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          historia.histDiagnostico,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          child: const Row(
                            children: [
                              Icon(Icons.edit),
                              SizedBox(width: 8),
                              Text('Editar'),
                            ],
                          ),
                          onTap: () {
                            Future.delayed(Duration.zero, () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => HistoriaClinicaFormScreen(
                                    historia: historia,
                                  ),
                                ),
                              );
                            });
                          },
                        ),
                        PopupMenuItem(
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Eliminar',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ],
                          ),
                          onTap: () {
                            Future.delayed(Duration.zero, () {
                              _deleteHistoria(context, historia.histId!);
                            });
                          },
                        ),
                      ],
                    ),
                    onTap: () {
                      _showDetailsDialog(context, historia);
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const HistoriaClinicaFormScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva Historia'),
      ),
    );
  }

  void _showDetailsDialog(BuildContext context, historia) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detalles de Historia Clínica'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SectionCard(
                title: 'Paciente',
                icon: Icons.person,
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    InfoRow(
                      label: 'Nombre completo',
                      value: historia.paciente.nombreCompleto,
                    ),
                    InfoRow(
                      label: 'DNI',
                      value: historia.paciente.pacDni,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Médico',
                icon: Icons.medical_services,
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    InfoRow(
                      label: 'Nombre completo',
                      value: historia.medico.nombreCompleto,
                    ),
                    InfoRow(
                      label: 'Especialidad',
                      value: historia.medico.espeNombre,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'Detalles de Atención',
                icon: Icons.medical_information,
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    InfoRow(
                      label: 'Fecha de Atención',
                      value: dateFormat.format(DateTime.parse(historia.histFechaAtencion)),
                      icon: Icons.calendar_today,
                    ),
                    InfoRow(
                      label: 'Diagnóstico',
                      value: historia.histDiagnostico,
                      icon: Icons.description,
                    ),
                    if (historia.histAnalisis != null && historia.histAnalisis!.isNotEmpty)
                      InfoRow(
                        label: 'Análisis',
                        value: historia.histAnalisis!,
                        icon: Icons.science,
                      ),
                    if (historia.histTratamiento != null && historia.histTratamiento!.isNotEmpty)
                      InfoRow(
                        label: 'Tratamiento',
                        value: historia.histTratamiento!,
                        icon: Icons.medication,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteHistoria(BuildContext context, int id) async {
    final provider = context.read<HistoriaClinicaProvider>();
    final success = await provider.deleteHistoria(id);
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                success ? Icons.check_circle : Icons.error,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  success
                      ? '✓ Historia clínica eliminada exitosamente'
                      : 'Error al eliminar: ${provider.error}',
                ),
              ),
            ],
          ),
          backgroundColor: success
              ? Colors.green
              : Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}

// Delegado de búsqueda para Historias Clínicas
class HistoriaClinicaSearchDelegate extends SearchDelegate<String> {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    return Consumer<HistoriaClinicaProvider>(
      builder: (context, provider, child) {
        final filteredHistorias = provider.historias.where((h) {
          final searchLower = query.toLowerCase();
          return h.paciente.nombreCompleto.toLowerCase().contains(searchLower) ||
                 h.medico.nombreCompleto.toLowerCase().contains(searchLower) ||
                 h.histDiagnostico.toLowerCase().contains(searchLower) ||
                 h.paciente.pacDni.toLowerCase().contains(searchLower);
        }).toList();

        if (filteredHistorias.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off,
                  size: 64,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(height: 16),
                Text(
                  'No se encontraron resultados',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Intenta con otro término de búsqueda',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        final dateFormat = DateFormat('dd/MM/yyyy');
        return ListView.builder(
          itemCount: filteredHistorias.length,
          itemBuilder: (context, index) {
            final historia = filteredHistorias[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(
                    Icons.medical_information,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                title: Text(historia.paciente.nombreCompleto),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dr. ${historia.medico.nombreCompleto}'),
                    Text(
                      dateFormat.format(DateTime.parse(historia.histFechaAtencion)),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                onTap: () {
                  close(context, '');
                },
              ),
            );
          },
        );
      },
    );
  }
}
