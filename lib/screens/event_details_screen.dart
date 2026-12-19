import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:summer_camp/config/workshop_constants.dart';
import 'package:summer_camp/providers/language_provider.dart';
import 'package:summer_camp/screens/registration_screen.dart';

class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({super.key});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    final activities = [
      (
        icon: '✍️',
        title: lang.t('event_act_writing_title'),
        desc: lang.t('event_act_writing_desc'),
        color: const Color(0xFF5C6BC0),
      ),
      (
        icon: '🖍️',
        title: lang.t('event_act_colouring_title'),
        desc: lang.t('event_act_colouring_desc'),
        color: const Color(0xFFE91E8C),
      ),
      (
        icon: '🎨',
        title: lang.t('event_act_drawing_title'),
        desc: lang.t('event_act_drawing_desc'),
        color: const Color(0xFFf97b06),
      ),
      (
        icon: '🧘',
        title: lang.t('event_act_yoga_title'),
        desc: lang.t('event_act_yoga_desc'),
        color: const Color(0xFF43A047),
      ),
      (
        icon: '🎵',
        title: lang.t('event_act_antakshari_title'),
        desc: lang.t('event_act_antakshari_desc'),
        color: const Color(0xFF8E24AA),
      ),
      (
        icon: '🎯',
        title: lang.t('event_act_games_title'),
        desc: lang.t('event_act_games_desc'),
        color: const Color(0xFF00897B),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('event_details_title')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF8C00), Color(0xFFf97b06)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFf97b06).withOpacity(0.28),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Center(
                              child: Text('🎉', style: TextStyle(fontSize: 24)),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              lang.t('event_hero_title'),
                              style: GoogleFonts.splineSans(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        lang.t('event_hero_subtitle'),
                        style: GoogleFonts.splineSans(
                          fontSize: 13.5,
                          color: Colors.white.withOpacity(0.92),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),
                _SectionHeader(lang.t('event_schedule_venue')),
                const SizedBox(height: 12),

                // Schedule & Venue Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFEEE6DF)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.calendar_today_rounded,
                        color: const Color(0xFFf97b06),
                        label: lang.t('event_date_label'),
                        value: lang.t('event_date_value'),
                      ),
                      const Divider(height: 22, color: Color(0xFFF0EBE6)),
                      _DetailRow(
                        icon: Icons.access_time_rounded,
                        color: const Color(0xFF00897B),
                        label: lang.t('event_time_label'),
                        value: lang.t('event_time_value'),
                      ),
                      const Divider(height: 22, color: Color(0xFFF0EBE6)),
                      _DetailRow(
                        icon: Icons.location_on_rounded,
                        color: const Color(0xFF5C6BC0),
                        label: lang.t('event_venue_label'),
                        value: lang.t('event_venue_value'),
                      ),
                      const Divider(height: 22, color: Color(0xFFF0EBE6)),
                      _DetailRow(
                        icon: Icons.cake_rounded,
                        color: const Color(0xFF43A047),
                        label: lang.t('event_age_label'),
                        value: lang.t('event_age_value'),
                      ),
                      const Divider(height: 22, color: Color(0xFFF0EBE6)),
                      _DetailRow(
                        icon: Icons.diversity_3_rounded,
                        color: const Color(0xFFE91E8C),
                        label: lang.t('event_open_invite_label'),
                        value: lang.t('event_open_invite_value'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),
                _SectionHeader(lang.t('event_activities_title')),
                const SizedBox(height: 12),

                ...activities.map(
                  (act) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ActivityCard(
                      icon: act.icon,
                      title: act.title,
                      description: act.desc,
                      color: act.color,
                    ),
                  ),
                ),

                const SizedBox(height: 14),
                _SectionHeader(lang.t('event_age_groups_title')),
                const SizedBox(height: 12),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: WorkshopConstants.ageGroups.map((group) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: group.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: group.color.withOpacity(0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: group.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${group.label} ${lang.t('years')}',
                            style: GoogleFonts.splineSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1A1A),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 28),

                // Register Child CTA
                Container(
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF8C00), Color(0xFFf97b06)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFf97b06).withOpacity(0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegistrationScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.app_registration_rounded,
                      color: Colors.white,
                    ),
                    label: Text(
                      lang.t('register_child'),
                      style: GoogleFonts.splineSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0xFFf97b06),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.splineSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF333333),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.splineSans(
                  fontSize: 11.5,
                  color: const Color(0xFF888888),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.splineSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A1A),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final String icon;
  final String title;
  final String description;
  final Color color;

  const _ActivityCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEE6DF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.splineSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.splineSans(
                    fontSize: 13,
                    color: const Color(0xFF666666),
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
}
