import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../models/student_profile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.user,
    required this.profile,
    required this.onOpenProfile,
  });

  final User user;
  final StudentProfile? profile;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final name = profile?.fullName ?? user.displayName ?? 'Student';
    final firstName = name.trim().split(' ').first;
    final completion = _profileCompletion(profile);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.all(constraints.maxWidth < 600 ? 20 : 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dashboard',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 22),
                  _WelcomeCard(
                    firstName: firstName,
                    onOpenProfile: onOpenProfile,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Your overview',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, cardConstraints) {
                      final columns = cardConstraints.maxWidth >= 760 ? 3 : 1;
                      final cardWidth = columns == 1
                          ? cardConstraints.maxWidth
                          : (cardConstraints.maxWidth - 28) / 3;
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          SizedBox(
                            width: cardWidth,
                            child: _OverviewCard(
                              icon: Icons.donut_large_rounded,
                              iconColor: campusPurple,
                              title: 'Profile complete',
                              value: '$completion%',
                              subtitle: completion == 100
                                  ? 'Your student details are up to date'
                                  : 'Add details to complete your profile',
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: _OverviewCard(
                              icon: Icons.calendar_month_rounded,
                              iconColor: const Color(0xFF248A67),
                              title: 'Academic year',
                              value: profile?.academicYear.isNotEmpty == true
                                  ? profile!.academicYear
                                  : 'Not set',
                              subtitle: 'Current year of study',
                            ),
                          ),
                          SizedBox(
                            width: cardWidth,
                            child: _OverviewCard(
                              icon: Icons.verified_user_rounded,
                              iconColor: const Color(0xFFE09A32),
                              title: 'Account status',
                              value: 'Active',
                              subtitle: 'Signed in with your student account',
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  _StudentSummary(
                    profile: profile,
                    onOpenProfile: onOpenProfile,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  int _profileCompletion(StudentProfile? student) {
    if (student == null) return 0;
    final fields = [
      student.fullName,
      student.studentId,
      student.email,
      student.department,
      student.academicYear,
    ];
    return (fields.where((field) => field.trim().isNotEmpty).length *
            100 /
            fields.length)
        .round();
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.firstName, required this.onOpenProfile});

  final String firstName;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF7357E1), Color(0xFF5038B7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final message = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good to see you, $firstName!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Here’s your student information at a glance.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.84)),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: onOpenProfile,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('View my profile'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.6)),
                ),
              ),
            ],
          );
          if (constraints.maxWidth < 540) return message;
          return Row(
            children: [
              Expanded(child: message),
              const SizedBox(width: 24),
              Icon(
                Icons.auto_awesome_rounded,
                size: 100,
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 160),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 21),
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: Color(0xFF777184))),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Color(0xFF8A8594)),
          ),
        ],
      ),
    );
  }
}

class _StudentSummary extends StatelessWidget {
  const _StudentSummary({required this.profile, required this.onOpenProfile});

  final StudentProfile? profile;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEAF2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Student information',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              TextButton.icon(
                onPressed: onOpenProfile,
                icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                label: const Text('Edit profile'),
              ),
            ],
          ),
          const Divider(height: 28),
          _SummaryRow(
            label: 'Full name',
            value: profile?.fullName ?? 'Complete your profile',
          ),
          _SummaryRow(label: 'Student ID', value: profile?.studentId ?? '—'),
          _SummaryRow(label: 'Department', value: profile?.department ?? '—'),
          _SummaryRow(
            label: 'Academic year',
            value: profile?.academicYear ?? '—',
          ),
          _SummaryRow(label: 'Email', value: profile?.email ?? '—'),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF777184)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
