// lib/features/jobs/screens/create_job_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/job_provider.dart';
import '../models/job_model.dart';
import '../../drivers/providers/driver_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class CreateJobScreen extends ConsumerStatefulWidget {
  const CreateJobScreen({super.key});

  @override
  ConsumerState<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends ConsumerState<CreateJobScreen> {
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
  String? _selectedDriverName;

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
      initialDate: DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    setState(() {
      _scheduledAt = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_scheduledAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a scheduled date and time'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_selectedDriverId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please assign a driver'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final currentUser = ref.read(currentUserProvider).value;
    if (currentUser == null) return;

    final job = JobModel(
      id: '',
      title: _titleCtrl.text.trim(),
      customerName: _customerCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      latitude: double.parse(_latCtrl.text.trim()),
      longitude: double.parse(_lngCtrl.text.trim()),
      contactName: _contactNameCtrl.text.trim(),
      contactPhone: _contactPhoneCtrl.text.trim(),
      scheduledAt: _scheduledAt!,
      assignedDriverId: _selectedDriverId!,
      status: JobStatus.assigned,
      notes: _notesCtrl.text.trim(),
      createdBy: currentUser.id,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final success =
        await ref.read(jobActionProvider.notifier).createJob(job);

    if (mounted) {
      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job created successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to create job. Try again.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionState = ref.watch(jobActionProvider);
    final isLoading = actionState is AsyncLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Job')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('Job Details'),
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
              const SizedBox(height: 8),
              const _SectionLabel('Contact'),
              _field(_contactNameCtrl, 'Contact Name',
                  icon: Icons.person_outline,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null),
              _field(_contactPhoneCtrl, 'Contact Phone',
                  icon: Icons.phone_outlined,
                  keyboard: TextInputType.phone,
                  validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                if (v.length < 7) return 'Invalid phone number';
                return null;
              }),
              const SizedBox(height: 8),
              const _SectionLabel('Schedule & Assignment'),

              // Date Time Picker
              GestureDetector(
                onTap: _pickDateTime,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).inputDecorationTheme.fillColor,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 20, color: AppColors.textSecondary),
                      const SizedBox(width: 12),
                      Text(
                        _scheduledAt == null
                            ? 'Select Scheduled Date & Time'
                            : DateFormat('MMM d, yyyy h:mm a')
                                .format(_scheduledAt!),
                        style: TextStyle(
                          color: _scheduledAt == null
                              ? AppColors.textSecondary
                              : null,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Driver Selector
              _DriverSelector(
                selectedId: _selectedDriverId,
                selectedName: _selectedDriverName,
                onSelected: (id, name) => setState(() {
                  _selectedDriverId = id;
                  _selectedDriverName = name;
                }),
              ),
              const SizedBox(height: 8),
              const _SectionLabel('Notes'),
              _field(_notesCtrl, 'Notes (optional)',
                  icon: Icons.notes_outlined, maxLines: 3),
              const SizedBox(height: 24),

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
                label: Text(isLoading ? 'Saving...' : 'Create Job'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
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

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}

class _DriverSelector extends ConsumerWidget {
  final String? selectedId;
  final String? selectedName;
  final void Function(String id, String name) onSelected;

  const _DriverSelector({
    required this.selectedId,
    required this.selectedName,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driversAsync = ref.watch(allDriversProvider);

    return driversAsync.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline, color: AppColors.error),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Failed to load drivers',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.error,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        error.toString(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                              height: 1.4,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => ref.invalidate(allDriversProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (drivers) {
        if (drivers.isEmpty) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No driver accounts yet',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.primary,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Create a driver account from the login screen first, then return here to assign the job.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                              height: 1.4,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DropdownButtonFormField<String>(
            initialValue: selectedId,
            decoration: const InputDecoration(
              labelText: 'Assign Driver',
              prefixIcon: Icon(Icons.person_pin_outlined, size: 20),
            ),
            items: drivers
                .map((d) => DropdownMenuItem(
                      value: d.userId,
                      child: Text(d.name ?? d.userId),
                    ))
                .toList(),
            onChanged: (id) {
              if (id == null) return;
              final driver = drivers.firstWhere((d) => d.userId == id);
              onSelected(id, driver.name ?? id);
            },
          ),
        );
      },
    );
  }
}
