import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:summer_camp/config/workshop_constants.dart';
import 'package:summer_camp/models/child_model.dart';
import 'package:summer_camp/providers/admin_dashboard_provider.dart';
import 'package:summer_camp/screens/admin/admin_widgets.dart';

class AdminOverviewPage extends StatefulWidget {
  const AdminOverviewPage({super.key});

  @override
  State<AdminOverviewPage> createState() => _AdminOverviewPageState();
}

class _AdminOverviewPageState extends State<AdminOverviewPage> {
  String _entrySearch = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminDashboardProvider>();

    if (!provider.isLive && !provider.isLoading) {
      return AdminGoLivePrompt(provider: provider);
    }

    if (provider.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AdminColors.accent),
            const SizedBox(height: 16),
            Text(
              'Connecting to live workshop stream...',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AdminCard(
            title: 'Stream Error',
            icon: Icons.error_outline_rounded,
            iconColor: AdminColors.danger,
            child: Text(
              provider.error!,
              style: GoogleFonts.inter(color: AdminColors.danger),
            ),
          ),
        ),
      );
    }

    final stats = provider.stats;
    final totalReg = stats['totalRegistrations'] ?? 0;
    final entriesDone = stats['entriesCompleted'] ?? 0;
    final remaining = stats['remaining'] ?? 0;
    final totalVolunteers = stats['totalVolunteers'] ?? 0;
    final completionRate = totalReg > 0 ? entriesDone / totalReg : 0.0;
    final completionPct = (completionRate * 100).toStringAsFixed(1);

    final activeVolunteerPhones = provider.enteredChildren
        .map((c) => c.markedByVolunteerPhone)
        .whereType<String>()
        .where((p) => p.isNotEmpty)
        .toSet()
        .length;

    final filteredEntries = _entrySearch.trim().isEmpty
        ? provider.enteredChildren
        : provider.enteredChildren.where((c) {
            final q = _entrySearch.trim().toLowerCase();
            return c.childName.toLowerCase().contains(q) ||
                c.childId.toLowerCase().contains(q) ||
                (c.branchName ?? '').toLowerCase().contains(q) ||
                (c.markedByVolunteerName ?? '').toLowerCase().contains(q);
          }).toList();

    final sortedBranches = provider.branchWiseRegistrations.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Overall Gate Progress Banner ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Satsang Bhawan Gate Check-In Progress',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$entriesDone of $totalReg registered children welcomed into Kids Workshop ($completionPct%)',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: const Color(0xFFCBD5E1),
                          ),
                        ),
                      ],
                    ),
                    AdminBadge(
                      label: '$completionPct% Welcomed',
                      color: const Color(0xFF22C55E),
                      icon: Icons.check_circle_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: completionRate,
                    minHeight: 8,
                    backgroundColor: Colors.white.withOpacity(0.12),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AdminColors.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── 4 Responsive KPI Cards ──
          AdminResponsiveGrid(
            children: [
              AdminKpiCard(
                title: 'Entries Done',
                value: '$entriesDone',
                caption: '$completionPct%',
                icon: Icons.login_rounded,
                color: AdminColors.accent,
                progress: completionRate,
                highlighted: true,
              ),
              AdminKpiCard(
                title: 'Awaiting Entry',
                value: '$remaining',
                caption: totalReg > 0
                    ? '${((remaining / totalReg) * 100).toStringAsFixed(0)}%'
                    : '0%',
                icon: Icons.hourglass_bottom_rounded,
                color: AdminColors.danger,
                progress: totalReg > 0 ? remaining / totalReg : 0,
              ),
              AdminKpiCard(
                title: 'Total Registered',
                value: '$totalReg',
                caption: '${sortedBranches.length} Satsang branches',
                icon: Icons.app_registration_rounded,
                color: AdminColors.indigo,
              ),
              AdminKpiCard(
                title: 'Sewadal / Volunteers',
                value: '$totalVolunteers',
                caption: '$activeVolunteerPhones serving at gate',
                icon: Icons.volunteer_activism_rounded,
                color: AdminColors.teal,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Main Content Split ──
          LayoutBuilder(
            builder: (context, constraints) {
              final entriesCard = AdminCard(
                title: 'Live Bhawan Entries',
                subtitle: 'Most recent Kids Workshop gate check-ins',
                icon: Icons.qr_code_scanner_rounded,
                iconColor: AdminColors.success,
                trailing: SizedBox(
                  width: 220,
                  height: 38,
                  child: TextField(
                    onChanged: (v) => setState(() => _entrySearch = v),
                    style: GoogleFonts.inter(fontSize: 12.5),
                    decoration: InputDecoration(
                      hintText: 'Filter entries...',
                      hintStyle: GoogleFonts.inter(
                        fontSize: 12.5,
                        color: AdminColors.textMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 16,
                        color: AdminColors.textMuted,
                      ),
                      filled: true,
                      fillColor: AdminColors.bg,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: const BorderSide(color: AdminColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: const BorderSide(color: AdminColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: const BorderSide(color: AdminColors.accent),
                      ),
                    ),
                  ),
                ),
                child: _RecentEntriesTable(entries: filteredEntries),
              );

              final rightColumn = Column(
                children: [
                  AdminCard(
                    title: 'Satsang Branch Check-Ins',
                    subtitle: 'Entries vs registered per Satsang branch',
                    icon: Icons.account_tree_rounded,
                    iconColor: AdminColors.accent,
                    child: sortedBranches.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'No branch registrations yet.',
                              style: GoogleFonts.inter(
                                color: AdminColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          )
                        : Column(
                            children: sortedBranches.map((e) {
                              final branchName = e.key;
                              final regCount = e.value;
                              final entered =
                                  provider.branchWiseEntries[branchName] ?? 0;
                              final ratio = regCount > 0 ? entered / regCount : 0.0;
                              final pct = (ratio * 100).round();

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 7),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            branchName,
                                            style: GoogleFonts.inter(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AdminColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '$entered / $regCount',
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AdminColors.accent,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        SizedBox(
                                          width: 38,
                                          child: Text(
                                            '$pct%',
                                            textAlign: TextAlign.right,
                                            style: GoogleFonts.inter(
                                              fontSize: 11.5,
                                              color: AdminColors.textSecondary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        minHeight: 6,
                                        backgroundColor: AdminColors.surfaceMuted,
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                          AdminColors.accent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                  const SizedBox(height: 16),
                  AdminCard(
                    title: 'Gender — Entered',
                    subtitle: 'Welcomed participants',
                    icon: Icons.pie_chart_rounded,
                    iconColor: AdminColors.indigo,
                    child: SizedBox(
                      height: 195,
                      child: _GenderPieChart(children: provider.enteredChildren),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AdminCard(
                    title: 'Age Group — Entered',
                    subtitle: 'Kids Workshop wristband groups',
                    icon: Icons.bar_chart_rounded,
                    iconColor: AdminColors.teal,
                    child: SizedBox(
                      height: 210,
                      child: _AgeBarChart(children: provider.enteredChildren),
                    ),
                  ),
                ],
              );

              if (constraints.maxWidth >= 1060) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: entriesCard),
                    const SizedBox(width: 20),
                    Expanded(flex: 2, child: rightColumn),
                  ],
                );
              }

              return Column(
                children: [
                  entriesCard,
                  const SizedBox(height: 20),
                  rightColumn,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Recent Entries Table ──
class _RecentEntriesTable extends StatelessWidget {
  final List<ChildModel> entries;

  const _RecentEntriesTable({required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.inbox_rounded,
                size: 34,
                color: AdminColors.textMuted,
              ),
              const SizedBox(height: 8),
              Text(
                'No matching entries yet.',
                style: GoogleFonts.inter(
                  color: AdminColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(AdminColors.bg),
        dataRowMinHeight: 52,
        dataRowMaxHeight: 56,
        columnSpacing: 22,
        horizontalMargin: 12,
        columns: [
          _col('Participant'),
          _col('Workshop ID'),
          _col('Satsang Branch'),
          _col('Marked By (Sewadar)'),
          _col('Entry Time'),
          _col('Status'),
        ],
        rows: entries.map<DataRow>((child) {
          final initial = child.childName.trim().isNotEmpty
              ? child.childName.trim()[0].toUpperCase()
              : '?';
          return DataRow(
            cells: [
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AdminColors.accent.withOpacity(0.12),
                      child: Text(
                        initial,
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AdminColors.accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          child.childName,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AdminColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${child.age} yrs • ${child.parentName}',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AdminColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AdminColors.accent.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    child.childId,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AdminColors.accentDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              DataCell(
                Text(
                  child.branchName ?? '—',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AdminColors.textPrimary,
                  ),
                ),
              ),
              DataCell(
                Text(
                  child.markedByVolunteerName ?? '—',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    color: AdminColors.textSecondary,
                  ),
                ),
              ),
              DataCell(
                Text(
                  formatAdminTime(child.entryTime),
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    color: AdminColors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const DataCell(
                AdminBadge(
                  label: 'Entered',
                  color: AdminColors.success,
                  icon: Icons.check_circle_rounded,
                ),
              ),
            ],
          );
        }).toList(),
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

// ── Gender Pie Chart ──
class _GenderPieChart extends StatelessWidget {
  final List<ChildModel> children;

  const _GenderPieChart({required this.children});

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return Center(
        child: Text(
          'No entered data yet',
          style: GoogleFonts.inter(
            color: AdminColors.textSecondary,
            fontSize: 13,
          ),
        ),
      );
    }

    final male = children.where((c) => c.gender == 'Male').length;
    final female = children.where((c) => c.gender == 'Female').length;
    final other = children.length - male - female;

    return Row(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 36,
                  sections: [
                    if (male > 0)
                      PieChartSectionData(
                        value: male.toDouble(),
                        color: AdminColors.accent,
                        title: '$male',
                        titleStyle: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        radius: 46,
                      ),
                    if (female > 0)
                      PieChartSectionData(
                        value: female.toDouble(),
                        color: AdminColors.indigo,
                        title: '$female',
                        titleStyle: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        radius: 46,
                      ),
                    if (other > 0)
                      PieChartSectionData(
                        value: other.toDouble(),
                        color: AdminColors.textMuted,
                        title: '$other',
                        titleStyle: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        radius: 46,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${children.length}',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Entered',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _LegendDot(color: AdminColors.accent, label: 'Male ($male)'),
            const SizedBox(height: 10),
            _LegendDot(color: AdminColors.indigo, label: 'Female ($female)'),
            if (other > 0) ...[
              const SizedBox(height: 10),
              _LegendDot(color: AdminColors.textMuted, label: 'Other ($other)'),
            ],
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AdminColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ── Age Group Bar Chart ──
class _AgeBarChart extends StatelessWidget {
  final List<ChildModel> children;

  const _AgeBarChart({required this.children});

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return Center(
        child: Text(
          'No entered data yet',
          style: GoogleFonts.inter(
            color: AdminColors.textSecondary,
            fontSize: 13,
          ),
        ),
      );
    }

    final counts = WorkshopConstants.ageGroups
        .map((g) => children.where((c) => g.contains(c.age)).length)
        .toList();
    final maxVal = counts.isEmpty ? 0 : counts.reduce((a, b) => a > b ? a : b);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (maxVal + 4).toDouble(),
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx >= 0 && idx < WorkshopConstants.ageGroups.length) {
                  final group = WorkshopConstants.ageGroups[idx];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      group.label,
                      style: GoogleFonts.inter(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: group.color,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: AdminColors.textMuted,
                ),
              ),
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) =>
              const FlLine(color: AdminColors.surfaceMuted, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(
          counts.length,
          (i) => BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: counts[i].toDouble(),
                color: WorkshopConstants.ageGroups[i].color,
                width: 18,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
