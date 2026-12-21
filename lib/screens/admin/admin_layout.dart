import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:summer_camp/providers/admin_dashboard_provider.dart';
import 'package:summer_camp/screens/admin/admin_analytics_page.dart';
import 'package:summer_camp/screens/admin/admin_children_page.dart';
import 'package:summer_camp/screens/admin/admin_overview_page.dart';
import 'package:summer_camp/screens/admin/admin_reports_page.dart';
import 'package:summer_camp/screens/admin/admin_volunteers_page.dart';
import 'package:summer_camp/screens/admin/admin_widgets.dart';

class AdminLayout extends StatefulWidget {
  const AdminLayout({super.key});

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  static const _pages = [
    AdminOverviewPage(),
    AdminChildrenPage(),
    AdminVolunteersPage(),
    AdminAnalyticsPage(),
    AdminReportsPage(),
  ];

  static const _menuItems = [
    _MenuItem(
      icon: Icons.space_dashboard_rounded,
      label: 'Overview',
      subtitle: 'Dhan Nirankar Ji! Live Satsang Bhawan gate check-in',
    ),
    _MenuItem(
      icon: Icons.child_care_rounded,
      label: 'Children',
      subtitle: 'Kids Workshop registrations, filters & CSV export',
    ),
    _MenuItem(
      icon: Icons.volunteer_activism_rounded,
      label: 'Volunteers',
      subtitle: 'Sewadal & Bhawan volunteers with entry counts',
    ),
    _MenuItem(
      icon: Icons.insights_rounded,
      label: 'Analytics',
      subtitle: 'Age groups, Satsang branches & registration trends',
    ),
    _MenuItem(
      icon: Icons.assessment_rounded,
      label: 'Reports',
      subtitle: 'Select data, print & export Excel / CSV reports',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminDashboardProvider>();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= 960;
    final currentMenu = _menuItems[_selectedIndex];

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AdminColors.bg,
      drawer: isDesktop
          ? null
          : Drawer(
              backgroundColor: AdminColors.sidebar,
              child: SafeArea(
                child: _buildSidebarContent(provider, isDrawer: true),
              ),
            ),
      body: Row(
        children: [
          if (isDesktop)
            Container(
              width: 256,
              decoration: const BoxDecoration(
                color: AdminColors.sidebar,
                border: Border(
                  right: BorderSide(color: Color(0xFF1E293B), width: 1),
                ),
              ),
              child: _buildSidebarContent(provider, isDrawer: false),
            ),
          Expanded(
            child: Column(
              children: [
                _buildTopHeader(context, provider, currentMenu, isDesktop),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: _pages,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(
    BuildContext context,
    AdminDashboardProvider provider,
    _MenuItem currentMenu,
    bool isDesktop,
  ) {
    final showCompact = MediaQuery.sizeOf(context).width < 640;

    return Container(
      height: 68,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 28 : 16),
      decoration: const BoxDecoration(
        color: AdminColors.surface,
        border: Border(bottom: BorderSide(color: AdminColors.border)),
      ),
      child: Row(
        children: [
          if (!isDesktop) ...[
            IconButton(
              icon: const Icon(Icons.menu_rounded, color: AdminColors.textPrimary),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              tooltip: 'Menu',
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentMenu.label,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AdminColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (!showCompact)
                  Text(
                    currentMenu.subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AdminColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          // Live stream status & control
          _LiveHeaderControl(provider: provider, compact: showCompact),
          if (!showCompact) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AdminColors.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 13,
                    color: AdminColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formattedDate(),
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(width: 12),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF8C00), AdminColors.accent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                'A',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarContent(
    AdminDashboardProvider provider, {
    required bool isDrawer,
  }) {
    final childCount = provider.children.length;
    final volunteerCount = provider.volunteers.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        // Brand Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF8C00), AdminColors.accent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/icon2.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kids Workshop',
                      style: GoogleFonts.inter(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      'Satsang Bhawan Admin',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Event context pill
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AdminColors.sidebarSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '25 Dec 2026 • 11:00 AM onwards',
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AdminColors.accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Sant Nirankari Satsang Bhawan, Shalimar Bagh',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'WORKSPACE',
            style: GoogleFonts.inter(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF64748B),
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Menu Items
        ...List.generate(_menuItems.length, (i) {
          final item = _menuItems[i];
          final isActive = _selectedIndex == i;
          final badgeCount = provider.isLive
              ? (i == 1 ? childCount : (i == 2 ? volunteerCount : null))
              : null;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  setState(() => _selectedIndex = i);
                  if (isDrawer) Navigator.pop(context);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AdminColors.accent.withOpacity(0.14)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isActive
                          ? AdminColors.accent.withOpacity(0.32)
                          : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        size: 19,
                        color: isActive
                            ? AdminColors.accent
                            : const Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.label,
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            fontWeight:
                                isActive ? FontWeight.w600 : FontWeight.w500,
                            color: isActive
                                ? Colors.white
                                : const Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                      if (badgeCount != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AdminColors.accent
                                : AdminColors.sidebarSurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$badgeCount',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),

        const Spacer(),

        // Bottom Live Connection Card
        Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AdminColors.sidebarSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: provider.isLive
                            ? const Color(0xFF22C55E)
                            : const Color(0xFF64748B),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        provider.isLive ? 'Stream Connected' : 'Stream Paused',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  provider.isLive
                      ? 'Receiving live Satsang Bhawan updates'
                      : 'Start live stream to monitor Kids Workshop entries',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: const Color(0xFF94A3B8),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 34,
                  child: TextButton(
                    onPressed: provider.isLive
                        ? () => provider.stopLive()
                        : () => provider.loadDashboard(),
                    style: TextButton.styleFrom(
                      backgroundColor: provider.isLive
                          ? AdminColors.danger.withOpacity(0.16)
                          : AdminColors.success.withOpacity(0.2),
                      foregroundColor: provider.isLive
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFF86EFAC),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      provider.isLive ? 'Pause Live' : 'Go Live',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          child: Text(
            '© 2026 Kids Workshop • Sant Nirankari Mission',
            style: GoogleFonts.inter(
              fontSize: 11,
              color: const Color(0xFF475569),
            ),
          ),
        ),
      ],
    );
  }

  String _formattedDate() {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }
}

class _LiveHeaderControl extends StatelessWidget {
  final AdminDashboardProvider provider;
  final bool compact;

  const _LiveHeaderControl({required this.provider, required this.compact});

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AdminColors.accent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AdminColors.accent,
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 8),
              Text(
                'Connecting...',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.accent,
                ),
              ),
            ],
          ],
        ),
      );
    }

    if (provider.isLive) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AdminColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AdminColors.success.withOpacity(0.28)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AdminColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'LIVE',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AdminColors.success,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () => provider.stopLive(),
              icon: const Icon(Icons.stop_rounded, size: 16),
              label: Text(
                'Stop',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AdminColors.danger,
                side: BorderSide(color: AdminColors.danger.withOpacity(0.35)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ],
      );
    }

    return ElevatedButton.icon(
      onPressed: () => provider.loadDashboard(),
      icon: const Icon(Icons.play_arrow_rounded, size: 18),
      label: Text(
        compact ? 'Live' : 'Go Live',
        style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AdminColors.success,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        minimumSize: Size.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String subtitle;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
  });
}
