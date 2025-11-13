import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/historia_clinica.dart';
import '../../domain/entities/paciente.dart';
import '../../domain/entities/medico.dart';
import '../providers/historia_clinica_provider.dart';
import '../providers/paciente_provider.dart';
import '../providers/medico_provider.dart';

class HistoriaClinicaFormScreen extends StatefulWidget {
  final HistoriaClinica? historia;

  const HistoriaClinicaFormScreen({super.key, this.historia});

  @override
  State<HistoriaClinicaFormScreen> createState() => _HistoriaClinicaFormScreenState();
}

class _HistoriaClinicaFormScreenState extends State<HistoriaClinicaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _diagnosticoController = TextEditingController();
  final _analisisController = TextEditingController();
  final _tratamientoController = TextEditingController();

  String? _selectedPacienteDni;
  int? _selectedMedicoCmp;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PacienteProvider>().loadPacientes();
      context.read<MedicoProvider>().loadMedicos();
    });

    if (widget.historia != null) {
      _diagnosticoController.text = widget.historia!.histDiagnostico;
      _analisisController.text = widget.historia!.histAnalisis ?? '';
      _tratamientoController.text = widget.historia!.histTratamiento ?? '';
      _selectedPacienteDni = widget.historia!.paciente.pacDni;
      _selectedMedicoCmp = widget.historia!.medico.medCmp;
      _selectedDate = DateTime.parse(widget.historia!.histFechaAtencion);
    }
  }

  @override
  void dispose() {
    _diagnosticoController.dispose();
    _analisisController.dispose();
    _tratamientoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.historia != null;
    final pacienteProvider = context.watch<PacienteProvider>();
    final medicoProvider = context.watch<MedicoProvider>();

    // Esperar a que se carguen pacientes y médicos
    if (pacienteProvider.isLoading || medicoProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? 'Editar Historia' : 'Nueva Historia'),
          elevation: 0,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Historia' : 'Nueva Historia'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Información del Paciente',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _showCreatePacienteDialog(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Nuevo'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: pacienteProvider.pacientes.any((p) => p.pacDni == _selectedPacienteDni) 
                          ? _selectedPacienteDni 
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Paciente *',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      items: pacienteProvider.pacientes.map((paciente) {
                        return DropdownMenuItem(
                          value: paciente.pacDni,
                          child: Text(
                            '${paciente.nombreCompleto} - ${paciente.pacDni}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedPacienteDni = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Por favor seleccione un paciente';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Información del Médico',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _showCreateMedicoDialog(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Nuevo'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: medicoProvider.medicos.any((m) => m.medCmp == _selectedMedicoCmp) 
                          ? _selectedMedicoCmp 
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Médico *',
                        prefixIcon: Icon(Icons.medical_services),
                        border: OutlineInputBorder(),
                      ),
                      items: medicoProvider.medicos.map((medico) {
                        return DropdownMenuItem(
                          value: medico.medCmp,
                          child: SizedBox(
                            width: 200,
                            child: Text(
                              '${medico.nombreCompleto} - ${medico.espeNombre}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedMedicoCmp = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Por favor seleccione un médico';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Datos de la Atención',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Fecha de Atención *'),
                      subtitle: Text(
                        DateFormat('dd/MM/yyyy').format(_selectedDate),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (date != null) {
                          setState(() {
                            _selectedDate = date;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _diagnosticoController,
                      decoration: const InputDecoration(
                        labelText: 'Diagnóstico *',
                        prefixIcon: Icon(Icons.description),
                        border: OutlineInputBorder(),
                        helperText: 'Mínimo 5 caracteres, máximo 500',
                      ),
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El diagnóstico es obligatorio';
                        }
                        if (value.trim().length < 5) {
                          return 'El diagnóstico debe tener al menos 5 caracteres';
                        }
                        if (value.trim().length > 500) {
                          return 'El diagnóstico debe tener máximo 500 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _analisisController,
                      decoration: const InputDecoration(
                        labelText: 'Análisis (Opcional)',
                        prefixIcon: Icon(Icons.science),
                        border: OutlineInputBorder(),
                        helperText: 'Máximo 1000 caracteres',
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value != null && value.trim().length > 1000) {
                          return 'El análisis debe tener máximo 1000 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _tratamientoController,
                      decoration: const InputDecoration(
                        labelText: 'Tratamiento (Opcional)',
                        prefixIcon: Icon(Icons.healing),
                        border: OutlineInputBorder(),
                        helperText: 'Máximo 1000 caracteres',
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value != null && value.trim().length > 1000) {
                          return 'El tratamiento debe tener máximo 1000 caracteres';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submitForm,
              icon: const Icon(Icons.save),
              label: Text(isEditing ? 'Actualizar' : 'Guardar'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedPacienteDni == null || _selectedMedicoCmp == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.warning, color: Colors.white),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Por favor complete todos los campos requeridos'),
              ),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Buscar los objetos completos
    final pacienteProvider = context.read<PacienteProvider>();
    final medicoProvider = context.read<MedicoProvider>();
    
    final paciente = pacienteProvider.pacientes.firstWhere(
      (p) => p.pacDni == _selectedPacienteDni,
    );
    final medico = medicoProvider.medicos.firstWhere(
      (m) => m.medCmp == _selectedMedicoCmp,
    );

    final historia = HistoriaClinica(
      histId: widget.historia?.histId,
      paciente: paciente,
      medico: medico,
      histFechaAtencion: DateFormat('yyyy-MM-dd').format(_selectedDate),
      histDiagnostico: _diagnosticoController.text.trim(),
      histAnalisis: _analisisController.text.trim().isEmpty 
          ? null 
          : _analisisController.text.trim(),
      histTratamiento: _tratamientoController.text.trim().isEmpty 
          ? null 
          : _tratamientoController.text.trim(),
    );

    final provider = context.read<HistoriaClinicaProvider>();
    bool success;

    if (widget.historia != null) {
      success = await provider.updateHistoria(widget.historia!.histId!, historia);
    } else {
      success = await provider.createHistoria(historia);
    }

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.historia != null 
                        ? '✓ Historia clínica actualizada exitosamente' 
                        : '✓ Historia clínica creada exitosamente',
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text('Error: ${provider.error}')),
              ],
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showCreatePacienteDialog(BuildContext context) {
    final dniController = TextEditingController();
    final nombreController = TextEditingController();
    final apellidoPaternoController = TextEditingController();
    final apellidoMaternoController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nuevo Paciente'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: dniController,
                  decoration: const InputDecoration(
                    labelText: 'DNI',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty ?? true ? 'Requerido' : null,
                ),
                const SizedBox(height: 12),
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
                  controller: apellidoPaternoController,
                  decoration: const InputDecoration(
                    labelText: 'Apellido Paterno',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty ?? true ? 'Requerido' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: apellidoMaternoController,
                  decoration: const InputDecoration(
                    labelText: 'Apellido Materno',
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
            onPressed: () => Navigator.pop(dialogContext),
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
                  await context.read<PacienteProvider>().createPaciente(newPaciente);
                  if (mounted) {
                    Navigator.pop(dialogContext);
                    setState(() {
                      _selectedPacienteDni = newPaciente.pacDni;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.white),
                            const SizedBox(width: 12),
                            const Expanded(child: Text('✓ Paciente creado exitosamente')),
                          ],
                        ),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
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

  void _showCreateMedicoDialog(BuildContext context) {
    final nombreController = TextEditingController();
    final apellidosController = TextEditingController();
    final especialidadController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nuevo Médico'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final newMedico = Medico(
                  medNombre: nombreController.text,
                  medApellidos: apellidosController.text,
                  espeNombre: especialidadController.text,
                );

                try {
                  final createdMedico = await context.read<MedicoProvider>().createMedico(newMedico);
                  if (mounted) {
                    Navigator.pop(dialogContext);
                    setState(() {
                      _selectedMedicoCmp = createdMedico?.medCmp;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.white),
                            const SizedBox(width: 12),
                            const Expanded(child: Text('✓ Médico creado exitosamente')),
                          ],
                        ),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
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
