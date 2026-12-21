import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:summer_camp/config/workshop_constants.dart';
import 'package:summer_camp/models/child_model.dart';
import 'package:summer_camp/providers/admin_dashboard_provider.dart';
import 'package:summer_camp/screens/admin/admin_widgets.dart';
import 'package:summer_camp/services/admin_export_service.dart';

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  bool _includeSummary = true;
  bool _includeDemographics = true;
  bool _includeBranches = true;
  bool _includeDaily = true;
  bool _includeChildren = true;
  bool _includeVolunteers = true;

  String _statusFilter = 'All';
  String _branchFilter = 'All Branches';

  AdminReportConfig get _config => AdminReportConfig(
        includeSummary: _includeSummary,
        includeDemographics: _includeDemographics,
        includeBranches: _includeBranches,
        includeDaily: _includeDaily,
        includeChildren: _includeChildren,
        includeVolunteers: _includeVolunteers,
        statusFilterLabel: _statusFilter,
        branchFilterLabel: _branchFilter,
      );

  List<ChildModel> _filteredChildren(List<ChildModel> all) {
    return all.where((c) {
      final matchesStatus = _statusFilter == 'All' ||
          (_statusFilter == 'Entered' && c.entryStatus) ||
          (_statusFilter == 'Awaiting Entry' && !c.entryStatus);
      final matchesBranch =
          _branchFilter == 'All Branches' || c.branchName == _branchFilter;
      return matchesStatus && matchesBranch;
    }).toList();
  }

  void _setAllSections(bool value) {
    setState(() {
      _includeSummary = value;
      _includeDemographics = value;
      _includeBranches = value;
      _includeDaily = value;
      _includeChildren = value;
      _includeVolunteers = value;
    });
  }

  Future<void> _export(
    BuildContext context,
    List<ChildModel> filteredChildren,
    List<Map<String, dynamic>> volunteers,
    AdminExportFormat format,
  ) async {
    try {
      final fileName = await AdminExportService.exportReport(
        children: filteredChildren,
        volunteers: volunteers,
        format: format,
        config: _config,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Exported $fileName'),
          backgroundColor: AdminColors.success,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed: $e'),
          backgroundColor: AdminColors.danger,
        ),
      );
    }
  }

  Future<void> _print(
    BuildContext context,
    List<ChildModel> filteredChildren,
    List<Map<String, dynamic>> volunteers,
  ) async {
    try {
      await AdminExportService.printReport(
        children: filteredChildren,
        volunteers: volunteers,
        config: _config,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Print failed: $e'),
          backgroundColor: AdminColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminDashboardProvider>();

    if (!provider.isLive && !provider.isLoading) {
      return AdminGoLivePrompt(
        provider: provider,
        title: 'Reports & Print Center',
        description:
            'Dhan Nirankar Ji! Start live tracking to select, preview, print, and export Kids Workshop reports.',
      );
    }

    final filteredChildren = _filteredChildren(provider.children);
    final volunteers = provider.volunteers;
    final canExport = _config.hasAnySection;
    final selectedCount = [
      _includeSummary,
      _includeDemographics,
      _includeBranches,
      _includeDaily,
      _includeChildren,
      _includeVolunteers,
    ].where((v) => v).length;

    final branchOptions = ['All Branches', ...WorkshopConstants.branches];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top Banner + Print / Export Actions ──
          AdminCard(
            title: 'Generate & Print Custom Report',
            subtitle:
                'Choose the sections and filters below, then print or download as Excel / CSV.',
            icon: Icons.assessment_rounded,
            iconColor: AdminColors.accent,
            trailing: AdminBadge(
              label: '$selectedCount / 6 sections selected',
              color: canExport ? AdminColors.indigo : AdminColors.danger,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AdminFilterDropdown(
                      value: _statusFilter,
                      items: const ['All', 'Entered', 'Awaiting Entry'],
                      icon: Icons.verified_outlined,
                      onChanged: (v) => setState(() => _statusFilter = v!),
                    ),
                    AdminFilterDropdown(
                      value: _branchFilter,
                      items: branchOptions,
                      icon: Icons.account_tree_outlined,
                      onChanged: (v) => setState(() => _branchFilter = v!),
                    ),
                    AdminBadge(
                      label: '${filteredChildren.length} participants',
                      color: AdminColors.accent,
                      icon: Icons.child_care_rounded,
                    ),
                    AdminBadge(
                      label: '${volunteers.length} volunteers',
                      color: AdminColors.teal,
                      icon: Icons.volunteer_activism_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ElevatedButton.icon(
                      onPressed: canExport
                          ? () => _print(context, filteredChildren, volunteers)
                          : null,
                      icon: const Icon(Icons.print_rounded, size: 18),
                      label: Text(
                        'Print Report',
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.sidebar,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 13,
                        ),
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: canExport
                          ? () => _export(
                                context,
                                filteredChildren,
                                volunteers,
                                AdminExportFormat.excel,
                              )
                          : null,
                      icon: const Icon(Icons.table_chart_rounded, size: 18),
                      label: Text(
                        'Export Excel (.xls)',
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.success,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 13,
                        ),
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: canExport
                          ? () => _export(
                                context,
                                filteredChildren,
                                volunteers,
                                AdminExportFormat.csv,
                              )
                          : null,
                      icon: const Icon(Icons.description_outlined, size: 18),
                      label: Text(
                        'Export CSV (.csv)',
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AdminColors.accentDark,
                        side: BorderSide(
                          color: AdminColors.accent.withOpacity(0.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 13,
                        ),
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── Section Selection Grid ──
          AdminCard(
            title: 'Select Data to Include',
            subtitle: 'Toggle which analytics and tables appear in your report',
            icon: Icons.tune_rounded,
            iconColor: AdminColors.indigo,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => _setAllSections(true),
                  child: Text(
                    'Select All',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.accentDark,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _setAllSections(false),
                  child: Text(
                    'Clear',
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 900
                    ? 3
                    : (constraints.maxWidth >= 540 ? 2 : 1);
                const spacing = 12.0;
                final itemWidth =
                    (constraints.maxWidth - spacing * (cols - 1)) / cols;

                final tiles = [
                  _SectionToggleCard(
                    width: itemWidth,
                    icon: Icons.speed_rounded,
                    color: AdminColors.accent,
                    title: 'Summary Metrics',
                    subtitle: 'Registrations, entries, rate & avg age',
                    value: _includeSummary,
                    onChanged: (v) => setState(() => _includeSummary = v),
                  ),
                  _SectionToggleCard(
                    width: itemWidth,
                    icon: Icons.pie_chart_rounded,
                    color: AdminColors.indigo,
                    title: 'Gender & Age Groups',
                    subtitle: 'Gender split & 6 wristband groups',
                    value: _includeDemographics,
                    onChanged: (v) => setState(() => _includeDemographics = v),
                  ),
                  _SectionToggleCard(
                    width: itemWidth,
                    icon: Icons.account_tree_rounded,
                    color: AdminColors.teal,
                    title: 'Satsang Branch Breakdown',
                    subtitle: 'Registered vs entered per branch',
                    value: _includeBranches,
                    onChanged: (v) => setState(() => _includeBranches = v),
                  ),
                  _SectionToggleCard(
                    width: itemWidth,
                    icon: Icons.show_chart_rounded,
                    color: AdminColors.success,
                    title: 'Daily Registrations',
                    subtitle: 'Last 7 days sign-up count',
                    value: _includeDaily,
                    onChanged: (v) => setState(() => _includeDaily = v),
                  ),
                  _SectionToggleCard(
                    width: itemWidth,
                    icon: Icons.child_care_rounded,
                    color: const Color(0xFFE91E8C),
                    title: 'Children List (${filteredChildren.length})',
                    subtitle: 'Filtered participant records & status',
                    value: _includeChildren,
                    onChanged: (v) => setState(() => _includeChildren = v),
                  ),
                  _SectionToggleCard(
                    width: itemWidth,
                    icon: Icons.volunteer_activism_rounded,
                    color: const Color(0xFF8E24AA),
                    title: 'Volunteers / Sewadars (${volunteers.length})',
                    subtitle: 'Team directory & entries marked',
                    value: _includeVolunteers,
                    onChanged: (v) => setState(() => _includeVolunteers = v),
                  ),
                ];

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: tiles,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionToggleCard extends StatelessWidget {
  final double width;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SectionToggleCard({
    required this.width,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: value ? color.withOpacity(0.05) : AdminColors.bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: value ? color.withOpacity(0.45) : AdminColors.border,
              width: value ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        color: AdminColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: value,
                activeColor: color,
                onChanged: (v) => onChanged(v ?? false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
