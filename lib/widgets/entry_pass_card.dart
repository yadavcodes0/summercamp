import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:summer_camp/config/workshop_constants.dart';
import 'package:summer_camp/models/child_model.dart';
import 'package:summer_camp/providers/language_provider.dart';

/// Ticket-style Entry Pass card designed for both on-screen display and
/// high-resolution PNG capture/sharing.
class EntryPassCard extends StatelessWidget {
  final ChildModel child;
  final Color outerBackgroundColor;

  const EntryPassCard({
    super.key,
    required this.child,
    this.outerBackgroundColor = const Color(0xFFFFF8F2),
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final ageGroup = WorkshopConstants.ageGroupFor(child.age);
    final branchDisplay =
        (child.branchName != null && child.branchName!.isNotEmpty)
        ? lang.t('branch_${child.branchName}')
        : '—';

    return Container(
      color: outerBackgroundColor,
      padding: const EdgeInsets.all(10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFEBD9C8), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFf97b06).withOpacity(0.14),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Top Ticket Header ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF8C00), Color(0xFFf97b06), Color(0xFFE55D00)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.5),
                              width: 1.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8.5),
                            child: Image.asset(
                              'assets/images/icon2.png',
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: Colors.white.withOpacity(0.2),
                                child: const Center(
                                  child: Text('🎨', style: TextStyle(fontSize: 20)),
                                ),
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
                                '${lang.t('kids_workshop')} 2026',
                                style: GoogleFonts.splineSans(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                lang.t('location'),
                                style: GoogleFonts.splineSans(
                                  fontSize: 11,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            lang.t('entry_pass_badge'),
                            style: GoogleFonts.splineSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFE55D00),
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.28),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.event_available_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              lang.t('pass_date_time'),
                              style: GoogleFonts.splineSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Participant Details Section ──
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.t('child_name_label').toUpperCase(),
                                style: GoogleFonts.splineSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF999999),
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                child.childName,
                                style: GoogleFonts.splineSans(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: (ageGroup?.color ?? const Color(0xFFf97b06))
                                .withOpacity(0.12),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: (ageGroup?.color ?? const Color(0xFFf97b06))
                                  .withOpacity(0.35),
                            ),
                          ),
                          child: Text(
                            '${child.age} ${lang.t('years')}',
                            style: GoogleFonts.splineSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ageGroup?.color ?? const Color(0xFFf97b06),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _PassField(
                            label: lang.t('workshop_id'),
                            value: child.childId,
                            valueColor: const Color(0xFFf97b06),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PassField(
                            label: lang.t('branch_label'),
                            value: branchDisplay,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _PassField(
                            label: lang.t('parent_label'),
                            value: child.parentName,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PassField(
                            label: lang.t('phone_label'),
                            value: child.phone,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Ticket Tear-Off Perforation Divider ──
              _TicketPerforationDivider(notchColor: outerBackgroundColor),

              // ── QR Code Stub ──
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFEEE6DF)),
                      ),
                      child: QrImageView(
                        data: child.childId,
                        version: QrVersions.auto,
                        size: 185,
                        backgroundColor: Colors.white,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: Color(0xFF1A1A1A),
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFf97b06).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFf97b06).withOpacity(0.25),
                        ),
                      ),
                      child: Text(
                        child.childId,
                        style: GoogleFonts.splineSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFf97b06),
                          letterSpacing: 1.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      lang.t('pass_footer_note'),
                      style: GoogleFonts.splineSans(
                        fontSize: 11,
                        color: const Color(0xFF777777),
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PassField extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _PassField({
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFF1A1A1A),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF3E8DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.splineSans(
              fontSize: 10.5,
              color: const Color(0xFF888888),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.splineSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _TicketPerforationDivider extends StatelessWidget {
  final Color notchColor;
  const _TicketPerforationDivider({required this.notchColor});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: CustomPaint(
              size: const Size(double.infinity, 1),
              painter: _DashedLinePainter(),
            ),
          ),
          Positioned(
            left: -12,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: notchColor,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFEBD9C8), width: 1.5),
              ),
            ),
          ),
          Positioned(
            right: -12,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: notchColor,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFEBD9C8), width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE2CFC0)
      ..strokeWidth = 1.5;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset((startX + dashWidth).clamp(0, size.width), 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
