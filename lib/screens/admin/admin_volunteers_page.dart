import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:summer_camp/config/workshop_constants.dart';
import 'package:summer_camp/providers/admin_dashboard_provider.dart';
import 'package:summer_camp/screens/admin/admin_widgets.dart';

class AdminVolunteersPage extends StatefulWidget {
  const AdminVolunteersPage({super.key});

  @override
  State<AdminVolunteersPage> createState() => _AdminVolunteersPageState();
}

class _AdminVolunteersPageState extends State<AdminVolunteersPage> {
  String _searchQuery = '';
  String _branchFilter = 'All Branches';
  String _dutyFilter = 'All';

  List<Map<String, dynamic>> _filter(List<Map<String, dynamic>> volunteers) {
    final q = _searchQuery.trim().toLowerCase();
    final list = volunteers.where((v) {
      final name = (v['full_name'] ?? '').toString().toLowerCase();
      final phone = (v['phone_number'] ?? '').toString().toLowerCase();
      final email = (v['email_address'] ?? '').toString().toLowerCase();
      final branch = (v['branch_name'] ?? '').toString();
      final onDuty = v['is_on_duty'] == true;

      final matchesSearch =
          q.isEmpty || name.contains(q) || phone.contains(q) || email.contains(q);
      final matchesBranch =
          _branchFilter == 'All Branches' || branch == _branchFilter;
      final matchesDuty = _dutyFilter == 'All' ||
          (_dutyFilter == 'On Gate' && onDuty) ||
          (_dutyFilter == 'Offline' && !onDuty);

      return matchesSearch && matchesBranch && matchesDuty;
    }).toList();

    // Show On Gate volunteers first.
    list.sort((a, b) {
      final aOn = a['is_on_duty'] == true ? 0 : 1;
      final bOn = b['is_on_duty'] == true ? 0 : 1;
      return aOn.compareTo(bOn);
    });
    return list;
  }

  /// Counts how many children were marked by a given volunteer phone.
  int _getEntryCount(AdminDashboardProvider provider, String? phone) {
    if (phone == null || phone.isEmpty) return 0;
    return provider.children
        .where((c) => c.markedByVolunteerPhone == phone)
        .length;
  }

  DateTime? _parseTimestamp(Object? raw) {
    if (raw is DateTime) return raw;
    if (raw is String && raw.isNotEmpty) {
      return DateTime.tryParse(raw)?.toLocal();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminDashboardProvider>();

    if (!provider.isLive && !provider.isLoading) {
      return AdminGoLivePrompt(
        provider: provider,
        title: 'Sewadal / Volunteer Directory',
        description:
            'Dhan Nirankar Ji! Start live tracking to view registered Bhawan volunteers, Satsang branches, and gate duty status.',
      );
    }

    final filtered = _filter(provider.volunteers);
    final totalVolunteers = provider.volunteers.length;
    final onGateCount =
        provider.volunteers.where((v) => v['is_on_duty'] == true).length;
    final totalEntriesMarked = provider.volunteers.fold<int>(0, (sum, v) {
      final phone = v['phone_number'] as String?;
      return sum + _getEntryCount(provider, phone);
    });

    final branchOptions = ['All Branches', ...WorkshopConstants.branches];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Summary KPIs ──
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 780 ? 3 : 1;
              const spacing = 16.0;
              final itemWidth =
                  (constraints.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: AdminKpiCard(
                      title: 'Registered Volunteers',
                      value: '$totalVolunteers',
                      icon: Icons.people_rounded,
                      color: AdminColors.teal,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: AdminKpiCard(
                      title: 'Serving at Entry Gate',
                      value: '$onGateCount',
                      caption: totalVolunteers > 0
                          ? '${((onGateCount / totalVolunteers) * 100).round()}%'
                          : '0%',
                      icon: Icons.sensors_rounded,
                      color: AdminColors.success,
                      highlighted: onGateCount > 0,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: AdminKpiCard(
                      title: 'Entries Marked by Sewadars',
                      value: '$totalEntriesMarked',
                      icon: Icons.verified_user_rounded,
                      color: AdminColors.accent,
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // ── Search & Filter Toolbar ──
          AdminCard(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 300,
                  height: 44,
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: GoogleFonts.inter(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search by name, phone, or email...',
                      hintStyle: GoogleFonts.inter(
                        fontSize: 13,
                        color: AdminColors.textMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AdminColors.textMuted,
                        size: 19,
                      ),
                      filled: true,
                      fillColor: AdminColors.bg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AdminColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AdminColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AdminColors.accent),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                AdminFilterDropdown(
                  value: _dutyFilter,
                  items: const ['All', 'On Gate', 'Offline'],
                  icon: Icons.sensors_rounded,
                  onChanged: (v) => setState(() => _dutyFilter = v!),
                ),
                AdminFilterDropdown(
                  value: _branchFilter,
                  items: branchOptions,
                  icon: Icons.account_tree_outlined,
                  onChanged: (v) => setState(() => _branchFilter = v!),
                ),
                AdminBadge(
                  label: '${filtered.length} volunteers',
                  color: AdminColors.teal,
                  icon: Icons.badge_rounded,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Volunteers Table ──
          AdminCard(
            padding: const EdgeInsets.all(8),
            child: filtered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 36),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.person_search_rounded,
                            size: 36,
                            color: AdminColors.textMuted,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No volunteers match the current filters.',
                            style: GoogleFonts.inter(
                              color: AdminColors.textSecondary,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AdminColors.bg),
                      dataRowMinHeight: 54,
                      dataRowMaxHeight: 58,
                      columnSpacing: 20,
                      columns: [
                        _col('Sewadar / Volunteer'),
                        _col('Gate Status'),
                        _col('Last Active'),
                        _col('Satsang Branch'),
                        _col('Phone'),
                        _col('Age'),
                        _col('Gender'),
                        _col('Email'),
                        _col('Entries Marked'),
                      ],
                      rows: filtered.map((v) {
                        final fullName = (v['full_name'] ?? '—').toString();
                        final initial = fullName.trim().isNotEmpty &&
                                fullName != '—'
                            ? fullName.trim()[0].toUpperCase()
                            : '?';
                        final phone = v['phone_number'] as String?;
                        final branch = v['branch_name'] as String?;
                        final onDuty = v['is_on_duty'] == true;
                        final lastActive = _parseTimestamp(v['last_active_at']);
                        final entryCount = _getEntryCount(provider, phone);

                        return DataRow(
                          cells: [
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor:
                                        (onDuty
                                                ? AdminColors.success
                                                : AdminColors.teal)
                                            .withOpacity(0.12),
                                    child: Text(
                                      initial,
                                      style: GoogleFonts.inter(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: onDuty
                                            ? AdminColors.success
                                            : AdminColors.teal,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    fullName,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AdminColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(
                              AdminBadge(
                                label: onDuty ? 'On Gate' : 'Offline',
                                color: onDuty
                                    ? AdminColors.success
                                    : AdminColors.textMuted,
                                icon: onDuty
                                    ? Icons.circle
                                    : Icons.circle_outlined,
                              ),
                            ),
                            DataCell(
                              Text(
                                formatAdminTime(lastActive),
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  color: AdminColors.textSecondary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            DataCell(
                              AdminBadge(
                                label: (branch != null && branch.isNotEmpty)
                                    ? branch
                                    : '—',
                                color: AdminColors.indigo,
                              ),
                            ),
                            DataCell(
                              Text(
                                phone ?? '—',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                '${v['age'] ?? '—'}',
                                style: GoogleFonts.inter(fontSize: 13),
                              ),
                            ),
                            DataCell(
                              Text(
                                '${v['gender'] ?? '—'}',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AdminColors.textSecondary,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                '${v['email_address'] ?? '—'}',
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  color: AdminColors.textSecondary,
                                ),
                              ),
                            ),
                            DataCell(
                              AdminBadge(
                                label: '$entryCount',
                                color: entryCount > 0
                                    ? AdminColors.success
                                    : AdminColors.textMuted,
                                icon: entryCount > 0
                                    ? Icons.check_circle_rounded
                                    : null,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  DataColumn _col(String label) {
    return DataColumn(
      label: Text(
        label,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
          color: AdminColors.textSecondary,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
