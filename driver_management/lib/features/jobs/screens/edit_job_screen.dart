// lib/features/jobs/screens/edit_job_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/job_provider.dart';
import '../models/job_model.dart';
import '../../drivers/providers/driver_provider.dart';
import '../../../core/theme/app_theme.dart';

class EditJobScreen extends ConsumerStatefulWidget {
  final String jobId;

  const EditJobScreen({super.key, required this.jobId});

  @override
  ConsumerState<EditJobScreen> createState() => _EditJobScreenState();
}

class _EditJobScreenState extends ConsumerState<EditJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _customerCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  final _contactNameCtrl = TextEditingController();
  final _contactPhoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime? _scheduledAt;
  String? _selectedDriverId;
  bool _initialized = false;

  void _initFrom(JobModel job) {
    if (_initialized) return;
    _initialized = true;
    _titleCtrl.text = job.title;
    _customerCtrl.text = job.customerName;
    _addressCtrl.text = job.address;
    _latCtrl.text = job.latitude.toString();
    _lngCtrl.text = job.longitude.toString();
    _contactNameCtrl.text = job.contactName;
    _contactPhoneCtrl.text = job.contactPhone;
    _notesCtrl.text = job.notes;
    _scheduledAt = job.scheduledAt;
    _selectedDriverId = job.assignedDriverId;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _customerCtrl.dispose();
    _addressCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _contactNameCtrl.dispose();
    _contactPhoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt ?? DateTime.now()),
    );
    if (time == null) return;
    setState(() {
      _scheduledAt =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_scheduledAt == null) return;

    final updates = {
      'title': _titleCtrl.text.trim(),
      'customerName': _customerCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'latitude': double.parse(_latCtrl.text.trim()),
      'longitude': double.parse(_lngCtrl.text.trim()),
      'contactName': _contactNameCtrl.text.trim(),
      'contactPhone': _contactPhoneCtrl.text.trim(),
      'notes': _notesCtrl.text.trim(),
      'scheduledAt': Timestamp.fromDate(_scheduledAt!),
      if (_selectedDriverId != null) 'assignedDriverId': _selectedDriverId,
    };

    final success = await ref
        .read(jobActionProvider.notifier)
        .updateJob(widget.jobId, updates);

    if (mounted) {
      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job updated successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update job'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobAsync = ref.watch(jobProvider(widget.jobId));
    final actionState = ref.watch(jobActionProvider);
    final isLoading = actionState is AsyncLoading;

    return jobAsync.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator())),
      error: (e, _) =>
          Scaffold(body: Center(child: Text(e.toString()))),
      data: (job) {
        if (job == null) {
          return const Scaffold(
              body: Center(child: Text('Job not found')));
        }

        // Don't allow editing completed/failed jobs
        if (job.status.isTerminal) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit Job')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'This job cannot be edited as it has already been completed or failed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
          );
        }

        _initFrom(job);

        return Scaffold(
          appBar: AppBar(title: const Text('Edit Job')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _field(_titleCtrl, 'Job Title',
                      icon: Icons.title,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null),
                  _field(_customerCtrl, 'Customer / Site Name',
                      icon: Icons.business_outlined,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null),
                  _field(_addressCtrl, 'Address',
                      icon: Icons.location_on_outlined,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null),
                  Row(
                    children: [
                      Expanded(
                        child: _field(_latCtrl, 'Latitude',
                            icon: Icons.gps_fixed,
                            keyboard: TextInputType.number,
                            validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (double.tryParse(v) == null) return 'Invalid';
                          return null;
                        }),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _field(_lngCtrl, 'Longitude',
                            icon: Icons.gps_fixed,
                            keyboard: TextInputType.number,
                            validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (double.tryParse(v) == null) return 'Invalid';
                          return null;
                        }),
                      ),
                    ],
                  ),
                  _field(_contactNameCtrl, 'Contact Name',
                      icon: Icons.person_outline,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null),
                  _field(_contactPhoneCtrl, 'Contact Phone',
                      icon: Icons.phone_outlined,
                      keyboard: TextInputType.phone,
                      validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (v.length < 7) return 'Invalid phone';
                    return null;
                  }),
                  GestureDetector(
                    onTap: _pickDateTime,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .inputDecorationTheme
                            .fillColor,
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined,
                              size: 20,
                              color: AppColors.textSecondary),
                          const SizedBox(width: 12),
                          Text(
                            _scheduledAt == null
                                ? 'Select Date & Time'
                                : DateFormat('MMM d, yyyy h:mm a')
                                    .format(_scheduledAt!),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _DriverDropdown(
                    selectedId: _selectedDriverId,
                    onSelected: (id) =>
                        setState(() => _selectedDriverId = id),
                  ),
                  _field(_notesCtrl, 'Notes (optional)',
                      icon: Icons.notes_outlined, maxLines: 3),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: isLoading ? null : _submit,
                    icon: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.save_outlined),
                    label:
                        Text(isLoading ? 'Saving...' : 'Save Changes'),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label, {
    IconData? icon,
    String? Function(String?)? validator,
    TextInputType? keyboard,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboard,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon, size: 20) : null,
          alignLabelWithHint: maxLines > 1,
        ),
      ),
    );
  }
}

class _DriverDropdown extends ConsumerWidget {
  final String? selectedId;
  final void Function(String) onSelected;

  const _DriverDropdown(
      {required this.selectedId, required this.onSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driversAsync = ref.watch(allDriversProvider);

    return driversAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: LinearProgressIndicator(),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (drivers) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<String>(
          initialValue: selectedId,
          decoration: const InputDecoration(
            labelText: 'Assigned Driver',
            prefixIcon: Icon(Icons.person_pin_outlined, size: 20),
          ),
          items: drivers
              .map((d) => DropdownMenuItem(
                    value: d.userId,
                    child: Text(d.name ?? d.userId),
                  ))
              .toList(),
          onChanged: (id) {
            if (id != null) onSelected(id);
          },
        ),
      ),
    );
  }
}
