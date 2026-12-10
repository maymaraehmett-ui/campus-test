import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/student_options.dart';
import '../models/student_profile.dart';
import '../services/student_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.user,
    required this.profile,
    required this.onSaved,
  });

  final User user;
  final StudentProfile? profile;
  final VoidCallback onSaved;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _studentIdController;
  late final TextEditingController _emailController;
  late String? _department;
  late String? _academicYear;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _nameController = TextEditingController(
      text: profile?.fullName ?? widget.user.displayName ?? '',
    );
    _studentIdController = TextEditingController(
      text: profile?.studentId ?? '',
    );
    _emailController = TextEditingController(
      text: profile?.email ?? widget.user.email ?? '',
    );
    _department = profile?.department.isNotEmpty == true
        ? profile!.department
        : null;
    _academicYear = profile?.academicYear.isNotEmpty == true
        ? profile!.academicYear
        : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studentIdController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final profile = StudentProfile(
        fullName: _nameController.text.trim(),
        studentId: _studentIdController.text.trim(),
        email: _emailController.text.trim(),
        department: _department!,
        academicYear: _academicYear!,
      );
      await StudentRepository().updateStudent(
        uid: widget.user.uid,
        profile: profile,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your profile has been updated.')),
      );
      widget.onSaved();
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message ?? 'Unable to save your profile.'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final departments = {
      if (_department != null && !studentDepartments.contains(_department))
        _department!,
      ...studentDepartments,
    }.toList();
    final years = {
      if (_academicYear != null &&
          !studentAcademicYears.contains(_academicYear))
        _academicYear!,
      ...studentAcademicYears,
    }.toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.all(constraints.maxWidth < 600 ? 20 : 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.profile == null
                        ? 'Complete your profile'
                        : 'My profile',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Keep your student information accurate and up to date.',
                    style: TextStyle(color: Color(0xFF777184)),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFEDEAF2)),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ProfileField(
                            controller: _nameController,
                            label: 'Full name',
                            icon: Icons.person_outline_rounded,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Enter your full name'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          _ProfileField(
                            controller: _studentIdController,
                            label: 'Student ID',
                            icon: Icons.badge_outlined,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Enter your student ID'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          _ProfileField(
                            controller: _emailController,
                            label: 'Email address',
                            icon: Icons.mail_outline_rounded,
                            readOnly: true,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _department,
                            decoration: const InputDecoration(
                              labelText: 'Department',
                              prefixIcon: Icon(Icons.account_balance_outlined),
                            ),
                            items: departments
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(
                                      value,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _department = value),
                            validator: (value) =>
                                value == null ? 'Select your department' : null,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _academicYear,
                            decoration: const InputDecoration(
                              labelText: 'Academic year',
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                            ),
                            items: years
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _academicYear = value),
                            validator: (value) => value == null
                                ? 'Select your academic year'
                                : null,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _isSaving ? null : _save,
                            child: _isSaving
                                ? const SizedBox.square(
                                    dimension: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Save changes'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: readOnly
            ? const Tooltip(
                message: 'Email is managed by Firebase Authentication',
                child: Icon(Icons.info_outline_rounded),
              )
            : null,
      ),
    );
  }
}
