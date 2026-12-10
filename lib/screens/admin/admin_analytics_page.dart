import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:summer_camp/config/workshop_constants.dart';
import 'package:summer_camp/providers/admin_dashboard_provider.dart';
import 'package:summer_camp/screens/admin/admin_widgets.dart';

class AdminAnalyticsPage extends StatelessWidget {
  const AdminAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminDashboardProvider>();

    if (!provider.isLive && !provider.isLoading) {
      return AdminGoLivePrompt(
        provider: provider,
        title: 'Kids Workshop Analytics',
        description:
            'Dhan Nirankar Ji! Start live tracking to view age groups, Satsang branch breakdown, and registration trends.',
      );
    }

    final children = provider.children;
    final total = children.length;
    final enteredTotal = children.where((c) => c.entryStatus).length;
    final entryRate = total > 0 ? enteredTotal / total : 0.0;

    final male = children.where((c) => c.gender == 'Male').length;
    final female = children.where((c) => c.gender == 'Female').length;
    final other = total - male - female;

    final ageCounts = WorkshopConstants.ageGroups
        .map((g) => children.where((c) => g.contains(c.age)).length)
        .toList();

    final now = DateTime.now();
    final totalToday = children
        .where(
          (c) =>
              c.createdAt.year == now.year &&
              c.createdAt.month == now.month &&
              c.createdAt.day == now.day,
        )
        .length;

    final avgAge = total > 0
        ? (children.map((c) => c.age).reduce((a, b) => a + b) / total)
            .toStringAsFixed(1)
        : '0';

    // Top branch by registrations
    final sortedBranches = provider.branchWiseRegistrations.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topBranchName =
        sortedBranches.isNotEmpty ? sortedBranches.first.key : '—';
    final topBranchCount =
        sortedBranches.isNotEmpty ? sortedBranches.first.value : 0;

    // Daily registrations (last 7 days)
    final dailyData = <String, int>{};
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final key = '${day.day}/${day.month}';
      dailyData[key] = children
          .where(
            (c) =>
                c.createdAt.day == day.day &&
                c.createdAt.month == day.month &&
                c.createdAt.year == day.year,
          )
          .length;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Summary KPIs ──
          AdminResponsiveGrid(
            children: [
              AdminKpiCard(
                title: 'Entry Rate',
                value: '${(entryRate * 100).toStringAsFixed(1)}%',
                caption: '$enteredTotal / $total',
                icon: Icons.trending_up_rounded,
                color: AdminColors.success,
                progress: entryRate,
                highlighted: true,
              ),
              AdminKpiCard(
                title: 'Average Age',
                value: total > 0 ? '$avgAge yrs' : '0',
                caption: '5–16 yrs (Kids Workshop)',
                icon: Icons.cake_rounded,
                color: AdminColors.indigo,
              ),
              AdminKpiCard(
                title: 'Registered Today',
                value: '$totalToday',
                icon: Icons.today_rounded,
                color: AdminColors.accent,
              ),
              AdminKpiCard(
                title: 'Top Satsang Branch',
                value: topBranchName,
                caption: '$topBranchCount reg',
                icon: Icons.emoji_events_rounded,
                color: AdminColors.teal,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Row 1: Gender + Age Distribution ──
          LayoutBuilder(
            builder: (context, constraints) {
              final genderCard = AdminCard(
                title: 'Gender Distribution',
                subtitle: 'All registered Kids Workshop participants ($total)',
                icon: Icons.pie_chart_rounded,
                iconColor: AdminColors.indigo,
                child: SizedBox(
                  height: 240,
                  child: _GenderChart(
                    male: male,
                    female: female,
                    other: other,
                  ),
                ),
              );

              final ageCard = AdminCard(
                title: 'Age Group Distribution',
                subtitle: 'Registered participants across 6 wristband groups',
                icon: Icons.bar_chart_rounded,
                iconColor: AdminColors.accent,
                child: SizedBox(
                  height: 240,
                  child: _AgeChart(counts: ageCounts),
                ),
              );

              if (constraints.maxWidth >= 900) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: genderCard),
                    const SizedBox(width: 20),
                    Expanded(child: ageCard),
                  ],
                );
              }

              return Column(
                children: [
                  genderCard,
                  const SizedBox(height: 20),
                  ageCard,
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // ── Row 2: Branch Comparison + Daily Trend ──
          LayoutBuilder(
            builder: (context, constraints) {
              final branchCard = AdminCard(
                title: 'Satsang Branch Registrations vs Check-Ins',
                subtitle: 'All Satsang branches ordered by registrations',
                icon: Icons.account_tree_rounded,
                iconColor: AdminColors.teal,
                child: sortedBranches.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'No branch data yet.',
                            style: GoogleFonts.inter(
                              color: AdminColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: sortedBranches.map((entry) {
                          final branch = entry.key;
                          final reg = entry.value;
                          final ent = provider.branchWiseEntries[branch] ?? 0;
                          final pct = reg > 0 ? (ent / reg * 100).round() : 0;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        branch,
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AdminColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '$ent entered / $reg reg',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AdminColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    AdminBadge(
                                      label: '$pct%',
                                      color: pct >= 50
                                          ? AdminColors.success
                                          : AdminColors.accent,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: reg > 0 ? ent / reg : 0,
                                    minHeight: 6,
                                    backgroundColor: AdminColors.surfaceMuted,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      AdminColors.teal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              );

              final dailyCard = AdminCard(
                title: 'Daily Registrations (Last 7 Days)',
                subtitle: 'New Kids Workshop sign-ups per day',
                icon: Icons.show_chart_rounded,
                iconColor: AdminColors.accent,
                child: SizedBox(
                  height: 260,
                  child: _DailyLineChart(data: dailyData),
                ),
              );

              if (constraints.maxWidth >= 960) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: branchCard),
                    const SizedBox(width: 20),
                    Expanded(flex: 3, child: dailyCard),
                  ],
                );
              }

              return Column(
                children: [
                  branchCard,
                  const SizedBox(height: 20),
                  dailyCard,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Gender Pie Chart ──
class _GenderChart extends StatelessWidget {
  final int male, female, other;
  const _GenderChart({
    required this.male,
    required this.female,
    required this.other,
  });

  @override
  Widget build(BuildContext context) {
    final total = male + female + other;
    if (total == 0) {
      return Center(
        child: Text(
          'No registration data yet',
          style: GoogleFonts.inter(
            color: AdminColors.textSecondary,
            fontSize: 13,
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 46,
                  sections: [
                    if (male > 0)
                      PieChartSectionData(
                        value: male.toDouble(),
                        color: AdminColors.accent,
                        title: '$male',
                        titleStyle: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        radius: 58,
                      ),
                    if (female > 0)
                      PieChartSectionData(
                        value: female.toDouble(),
                        color: AdminColors.indigo,
                        title: '$female',
                        titleStyle: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        radius: 58,
                      ),
                    if (other > 0)
                      PieChartSectionData(
                        value: other.toDouble(),
                        color: AdminColors.textMuted,
                        title: '$other',
                        titleStyle: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        radius: 58,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$total',
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Total',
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
        const SizedBox(width: 16),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GenderLegend(color: AdminColors.accent, label: 'Male', count: male, total: total),
            const SizedBox(height: 12),
            _GenderLegend(color: AdminColors.indigo, label: 'Female', count: female, total: total),
            if (other > 0) ...[
              const SizedBox(height: 12),
              _GenderLegend(color: AdminColors.textMuted, label: 'Other', count: other, total: total),
            ],
          ],
        ),
      ],
    );
  }
}

class _GenderLegend extends StatelessWidget {
  final Color color;
  final String label;
  final int count;
  final int total;

  const _GenderLegend({
    required this.color,
    required this.label,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (count / total * 100).round() : 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AdminColors.textPrimary,
              ),
            ),
            Text(
              '$count ($pct%)',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AdminColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Age Bar Chart ──
class _AgeChart extends StatelessWidget {
  final List<int> counts;
  const _AgeChart({required this.counts});

  @override
  Widget build(BuildContext context) {
    final maxCount =
        counts.isEmpty ? 0 : counts.reduce((a, b) => a > b ? a : b);
    final maxY = (maxCount + 4).toDouble();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= WorkshopConstants.ageGroups.length) {
                  return const SizedBox.shrink();
                }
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
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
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
                width: 22,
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

// ── Daily Line Chart ──
class _DailyLineChart extends StatelessWidget {
  final Map<String, int> data;
  const _DailyLineChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    final maxY = entries.isNotEmpty
        ? (entries.map((e) => e.value).reduce((a, b) => a > b ? a : b) + 3)
            .toDouble()
        : 3.0;

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY,
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 36,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i >= 0 && i < entries.length) {
                  return SideTitleWidget(
                    meta: meta,
                    space: 8,
                    child: Text(
                      entries[i].key,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AdminColors.textSecondary,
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
              reservedSize: 30,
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
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) =>
              const FlLine(color: AdminColors.surfaceMuted, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(
              entries.length,
              (i) => FlSpot(i.toDouble(), entries[i].value.toDouble()),
            ),
            isCurved: true,
            color: AdminColors.accent,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: 4.5,
                color: AdminColors.accent,
                strokeWidth: 2,
                strokeColor: Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  AdminColors.accent.withOpacity(0.2),
                  AdminColors.accent.withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
