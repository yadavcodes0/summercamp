import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:summer_camp/config/workshop_constants.dart';
import 'package:summer_camp/models/child_model.dart';
import 'package:summer_camp/providers/admin_dashboard_provider.dart';
import 'package:summer_camp/screens/admin/admin_widgets.dart';
import 'package:summer_camp/services/file_saver.dart';

class AdminChildrenPage extends StatefulWidget {
  const AdminChildrenPage({super.key});

  @override
  State<AdminChildrenPage> createState() => _AdminChildrenPageState();
}

class _AdminChildrenPageState extends State<AdminChildrenPage> {
  String _searchQuery = '';
  String _statusFilter = 'All';
  String _genderFilter = 'All';
  String _branchFilter = 'All Branches';

  List<ChildModel> _filter(List<ChildModel> children) {
    final q = _searchQuery.trim().toLowerCase();
    return children.where((c) {
      final matchesSearch =
          q.isEmpty ||
          c.childName.toLowerCase().contains(q) ||
          c.childId.toLowerCase().contains(q) ||
          c.parentName.toLowerCase().contains(q) ||
          c.phone.contains(q);

      final matchesStatus =
          _statusFilter == 'All' ||
          (_statusFilter == 'Entered' && c.entryStatus) ||
          (_statusFilter == 'Awaiting Entry' && !c.entryStatus);

      final matchesGender = _genderFilter == 'All' || c.gender == _genderFilter;

      final matchesBranch =
          _branchFilter == 'All Branches' || c.branchName == _branchFilter;

      return matchesSearch && matchesStatus && matchesGender && matchesBranch;
    }).toList();
  }

  String _csvCell(Object? value) {
    final text = (value ?? '').toString();
    if (text.contains(',') || text.contains('"') || text.contains('\n')) {
      return '"${text.replaceAll('"', '""')}"';
    }
    return text;
  }

  void _exportCsv(List<ChildModel> data) {
    final header =
        'Child Name,Age,Gender,Branch,Workshop ID,Parent,Phone,Address,Entry Status,Entry Time,Marked By\n';
    final rows = data
        .map((c) {
          return [
            _csvCell(c.childName),
            _csvCell(c.age),
            _csvCell(c.gender ?? ''),
            _csvCell(c.branchName ?? ''),
            _csvCell(c.childId),
            _csvCell(c.parentName),
            _csvCell(c.phone),
            _csvCell(c.address),
            _csvCell(c.entryStatus ? 'Entered' : 'Not Entered'),
            _csvCell(c.entryTime?.toIso8601String() ?? ''),
            _csvCell(c.markedByVolunteerName ?? ''),
          ].join(',');
        })
        .join('\n');

    FileSaver.saveFile('children_data.csv', header + rows);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminDashboardProvider>();

    if (!provider.isLive && !provider.isLoading) {
      return AdminGoLivePrompt(
        provider: provider,
        title: 'Kids Workshop Participants',
        description:
            'Dhan Nirankar Ji! Start live tracking to browse, filter, and export Kids Workshop registrations.',
      );
    }

    final filtered = _filter(provider.children);
    final enteredCount = filtered.where((c) => c.entryStatus).length;
    final remainingCount = filtered.length - enteredCount;

    final branchOptions = ['All Branches', ...WorkshopConstants.branches];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Filter & Action Toolbar ──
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
                      hintText: 'Search child, Workshop ID, parent, or phone...',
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
                  value: _statusFilter,
                  items: const ['All', 'Entered', 'Awaiting Entry'],
                  icon: Icons.verified_outlined,
                  onChanged: (v) => setState(() => _statusFilter = v!),
                ),
                AdminFilterDropdown(
                  value: _genderFilter,
                  items: const ['All', 'Male', 'Female'],
                  icon: Icons.wc_rounded,
                  onChanged: (v) => setState(() => _genderFilter = v!),
                ),
                AdminFilterDropdown(
                  value: _branchFilter,
                  items: branchOptions,
                  icon: Icons.account_tree_outlined,
                  onChanged: (v) => setState(() => _branchFilter = v!),
                ),
                ElevatedButton.icon(
                  onPressed: filtered.isEmpty ? null : () => _exportCsv(filtered),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    'Export CSV',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Summary Pills ──
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AdminBadge(
                label: '${filtered.length} participants',
                color: AdminColors.indigo,
                icon: Icons.people_alt_rounded,
              ),
              AdminBadge(
                label: '$enteredCount entered Bhawan',
                color: AdminColors.success,
                icon: Icons.check_circle_rounded,
              ),
              AdminBadge(
                label: '$remainingCount awaiting entry',
                color: AdminColors.danger,
                icon: Icons.schedule_rounded,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ── Data Table ──
          AdminCard(
            padding: const EdgeInsets.all(8),
            child: filtered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 36),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 36,
                            color: AdminColors.textMuted,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No children match the current filters.',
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
                        _col('Child Name'),
                        _col('Age'),
                        _col('Gender'),
                        _col('Satsang Branch'),
                        _col('Workshop ID'),
                        _col('Parent'),
                        _col('Phone'),
                        _col('Status'),
                        _col('Entry Time'),
                        _col('Marked By'),
                      ],
                      rows: filtered.map((c) {
                        final ageGroup = WorkshopConstants.ageGroupFor(c.age);
                        final initial = c.childName.trim().isNotEmpty
                            ? c.childName.trim()[0].toUpperCase()
                            : '?';
                        return DataRow(
                          cells: [
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor:
                                        (ageGroup?.color ?? AdminColors.accent)
                                            .withOpacity(0.14),
                                    child: Text(
                                      initial,
                                      style: GoogleFonts.inter(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: ageGroup?.color ??
                                            AdminColors.accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    c.childName,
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
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (ageGroup != null) ...[
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: ageGroup.color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Text(
                                    '${c.age}',
                                    style: GoogleFonts.inter(fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(
                              Text(
                                c.gender ?? '—',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AdminColors.textSecondary,
                                ),
                              ),
                            ),
                            DataCell(
                              AdminBadge(
                                label: c.branchName ?? '—',
                                color: AdminColors.teal,
                              ),
                            ),
                            DataCell(
                              Text(
                                c.childId,
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  color: AdminColors.accentDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                c.parentName,
                                style: GoogleFonts.inter(fontSize: 13),
                              ),
                            ),
                            DataCell(
                              Text(
                                c.phone,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            DataCell(
                              AdminBadge(
                                label: c.entryStatus
                                    ? 'Entered'
                                    : 'Awaiting Entry',
                                color: c.entryStatus
                                    ? AdminColors.success
                                    : AdminColors.danger,
                              ),
                            ),
                            DataCell(
                              Text(
                                formatAdminTime(c.entryTime),
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                c.markedByVolunteerName ?? '—',
                                style: GoogleFonts.inter(
                                  fontSize: 12.5,
                                  fontWeight: c.markedByVolunteerName != null
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: c.markedByVolunteerName != null
                                      ? AdminColors.indigo
                                      : AdminColors.textMuted,
                                ),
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
