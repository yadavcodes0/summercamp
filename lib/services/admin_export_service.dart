import 'package:summer_camp/config/workshop_constants.dart';
import 'package:summer_camp/models/child_model.dart';
import 'package:summer_camp/services/file_saver.dart';
import 'package:summer_camp/services/print_helper.dart';

enum AdminExportFormat { excel, csv }

class AdminReportConfig {
  final bool includeSummary;
  final bool includeDemographics;
  final bool includeBranches;
  final bool includeDaily;
  final bool includeChildren;
  final bool includeVolunteers;
  final String statusFilterLabel;
  final String branchFilterLabel;

  const AdminReportConfig({
    this.includeSummary = true,
    this.includeDemographics = true,
    this.includeBranches = true,
    this.includeDaily = true,
    this.includeChildren = true,
    this.includeVolunteers = true,
    this.statusFilterLabel = 'All',
    this.branchFilterLabel = 'All Branches',
  });

  bool get hasAnySection =>
      includeSummary ||
      includeDemographics ||
      includeBranches ||
      includeDaily ||
      includeChildren ||
      includeVolunteers;
}

class AdminExportService {
  /// Exports configurable data & analytics as Excel (.xls) or CSV (.csv).
  static Future<String> exportReport({
    required List<ChildModel> children,
    required List<Map<String, dynamic>> volunteers,
    required AdminExportFormat format,
    AdminReportConfig config = const AdminReportConfig(),
  }) async {
    if (format == AdminExportFormat.excel) {
      const fileName = 'kids_workshop_report.xls';
      final content = buildReportExcelXml(
        children: children,
        volunteers: volunteers,
        config: config,
      );
      await FileSaver.saveFile(fileName, content);
      return fileName;
    }

    const fileName = 'kids_workshop_report.csv';
    final content = buildReportCsv(
      children: children,
      volunteers: volunteers,
      config: config,
    );
    await FileSaver.saveFile(fileName, content);
    return fileName;
  }

  /// Opens a print-ready HTML report (or shares it on mobile).
  static Future<void> printReport({
    required List<ChildModel> children,
    required List<Map<String, dynamic>> volunteers,
    AdminReportConfig config = const AdminReportConfig(),
  }) async {
    final html = buildPrintableHtmlReport(
      children: children,
      volunteers: volunteers,
      config: config,
    );
    await PrintHelper.printHtml('kids_workshop_report.html', html);
  }

  /// Exports a filtered list of children as CSV.
  static Future<String> exportChildrenCsv(List<ChildModel> data) async {
    const fileName = 'children_data.csv';
    await FileSaver.saveFile(fileName, buildChildrenCsv(data));
    return fileName;
  }

  static String buildChildrenCsv(List<ChildModel> data) {
    final buf = StringBuffer('\uFEFF');
    buf.writeln(
      'Child Name,Age,Age Group,Gender,Satsang Branch,Workshop ID,Parent,Phone,Address,Entry Status,Entry Time,Marked By',
    );
    for (final c in data) {
      final groupLabel = WorkshopConstants.ageGroupFor(c.age)?.label ?? '';
      buf.writeln(
        [
          _csvCell(c.childName),
          _csvCell(c.age),
          _csvCell(groupLabel),
          _csvCell(c.gender ?? ''),
          _csvCell(c.branchName ?? ''),
          _csvCell(c.childId),
          _csvCell(c.parentName),
          _csvCell(c.phone),
          _csvCell(c.address),
          _csvCell(c.entryStatus ? 'Entered' : 'Awaiting Entry'),
          _csvCell(c.entryTime?.toIso8601String() ?? ''),
          _csvCell(c.markedByVolunteerName ?? ''),
        ].join(','),
      );
    }
    return buf.toString();
  }

  static String buildReportCsv({
    required List<ChildModel> children,
    required List<Map<String, dynamic>> volunteers,
    AdminReportConfig config = const AdminReportConfig(),
  }) {
    final summary = _computeAnalytics(children, volunteers);
    final buf = StringBuffer('\uFEFF');

    void writeRow(List<Object?> cells) {
      buf.writeln(cells.map(_csvCell).join(','));
    }

    writeRow(['Kids Workshop 2026 - Report']);
    writeRow(['Venue', 'Sant Nirankari Satsang Bhawan, Shalimar Bagh']);
    writeRow([
      'Filters',
      'Status: ${config.statusFilterLabel} | Branch: ${config.branchFilterLabel}',
    ]);
    writeRow(['Generated At', DateTime.now().toIso8601String()]);
    buf.writeln();

    if (config.includeSummary) {
      writeRow(['SUMMARY METRICS']);
      writeRow(['Metric', 'Value']);
      for (final row in summary.kpis) {
        writeRow([row.label, row.value]);
      }
      buf.writeln();
    }

    if (config.includeDemographics) {
      writeRow(['GENDER DISTRIBUTION']);
      writeRow(['Gender', 'Count', 'Percentage']);
      for (final row in summary.genderRows) {
        writeRow([row.label, row.count, row.percentage]);
      }
      buf.writeln();

      writeRow(['AGE GROUP DISTRIBUTION']);
      writeRow(['Age Group', 'Wristband Color', 'Registered', 'Entered']);
      for (final row in summary.ageRows) {
        writeRow([row.label, row.bandName, row.registered, row.entered]);
      }
      buf.writeln();
    }

    if (config.includeBranches) {
      writeRow(['SATSANG BRANCH BREAKDOWN']);
      writeRow([
        'Branch',
        'Registered',
        'Entered',
        'Awaiting Entry',
        'Entry Rate',
      ]);
      for (final row in summary.branchRows) {
        writeRow([
          row.branch,
          row.registered,
          row.entered,
          row.remaining,
          row.entryRate,
        ]);
      }
      buf.writeln();
    }

    if (config.includeDaily) {
      writeRow(['DAILY REGISTRATIONS (LAST 7 DAYS)']);
      writeRow(['Date', 'Registrations']);
      for (final row in summary.dailyRows) {
        writeRow([row.dateLabel, row.count]);
      }
      buf.writeln();
    }

    if (config.includeChildren) {
      writeRow(['CHILDREN / PARTICIPANTS']);
      writeRow([
        'Child Name',
        'Age',
        'Age Group',
        'Gender',
        'Satsang Branch',
        'Workshop ID',
        'Parent Name',
        'Phone',
        'Address',
        'Entry Status',
        'Entry Time',
        'Marked By (Sewadar)',
        'Registered At',
      ]);
      for (final c in children) {
        writeRow([
          c.childName,
          c.age,
          WorkshopConstants.ageGroupFor(c.age)?.label ?? '',
          c.gender ?? '',
          c.branchName ?? '',
          c.childId,
          c.parentName,
          c.phone,
          c.address,
          c.entryStatus ? 'Entered' : 'Awaiting Entry',
          c.entryTime?.toIso8601String() ?? '',
          c.markedByVolunteerName ?? '',
          c.createdAt.toIso8601String(),
        ]);
      }
      buf.writeln();
    }

    if (config.includeVolunteers) {
      writeRow(['VOLUNTEERS / SEWADARS']);
      writeRow([
        'Full Name',
        'Gate Status',
        'Age',
        'Gender',
        'Satsang Branch',
        'Phone',
        'Email',
        'Address',
        'Entries Marked',
      ]);
      for (final v in volunteers) {
        final phone = (v['phone_number'] ?? '').toString();
        final onDuty = v['is_on_duty'] == true;
        final markedCount = phone.isEmpty
            ? 0
            : children.where((c) => c.markedByVolunteerPhone == phone).length;
        writeRow([
          v['full_name'] ?? '',
          onDuty ? 'On Gate' : 'Offline',
          v['age'] ?? '',
          v['gender'] ?? '',
          v['branch_name'] ?? '',
          phone,
          v['email_address'] ?? '',
          v['address'] ?? '',
          markedCount,
        ]);
      }
    }

    return buf.toString();
  }

  /// Generates a styled multi-sheet Excel 2003 XML (.xls) workbook containing
  /// only the selected sections from [config], with tailored column widths and
  /// merged section banners.
  static String buildReportExcelXml({
    required List<ChildModel> children,
    required List<Map<String, dynamic>> volunteers,
    AdminReportConfig config = const AdminReportConfig(),
  }) {
    final summary = _computeAnalytics(children, volunteers);

    final buf = StringBuffer();
    buf.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buf.writeln('<?mso-application progid="Excel.Sheet"?>');
    buf.writeln(
      '<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" '
      'xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">',
    );
    buf.writeln('''<Styles>
  <Style ss:ID="Default" ss:Name="Normal">
    <Alignment ss:Vertical="Center"/>
    <Font ss:FontName="Calibri" ss:Size="11" ss:Color="#0F172A"/>
  </Style>
  <Style ss:ID="Banner">
    <Alignment ss:Horizontal="Left" ss:Vertical="Center"/>
    <Font ss:FontName="Calibri" ss:Size="14" ss:Bold="1" ss:Color="#FFFFFF"/>
    <Interior ss:Color="#F97B06" ss:Pattern="Solid"/>
  </Style>
  <Style ss:ID="Section">
    <Alignment ss:Horizontal="Left" ss:Vertical="Center"/>
    <Font ss:FontName="Calibri" ss:Size="11.5" ss:Bold="1" ss:Color="#E55D00"/>
    <Interior ss:Color="#FFF3E0" ss:Pattern="Solid"/>
    <Borders>
      <Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="2" ss:Color="#F97B06"/>
    </Borders>
  </Style>
  <Style ss:ID="TableHeader">
    <Alignment ss:Horizontal="Left" ss:Vertical="Center"/>
    <Font ss:FontName="Calibri" ss:Size="11" ss:Bold="1" ss:Color="#FFFFFF"/>
    <Interior ss:Color="#0F172A" ss:Pattern="Solid"/>
    <Borders>
      <Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#CBD5E1"/>
      <Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#1E293B"/>
      <Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#1E293B"/>
    </Borders>
  </Style>
  <Style ss:ID="MetaLabel">
    <Alignment ss:Vertical="Center"/>
    <Font ss:FontName="Calibri" ss:Size="10.5" ss:Bold="1" ss:Color="#475569"/>
    <Interior ss:Color="#F8FAFC" ss:Pattern="Solid"/>
    <Borders>
      <Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
      <Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
      <Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
      <Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
    </Borders>
  </Style>
  <Style ss:ID="Cell">
    <Alignment ss:Vertical="Center"/>
    <Font ss:FontName="Calibri" ss:Size="10.5" ss:Color="#0F172A"/>
    <Interior ss:Color="#FFFFFF" ss:Pattern="Solid"/>
    <Borders>
      <Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
      <Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
      <Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
      <Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
    </Borders>
  </Style>
  <Style ss:ID="CellAlt">
    <Alignment ss:Vertical="Center"/>
    <Font ss:FontName="Calibri" ss:Size="10.5" ss:Color="#0F172A"/>
    <Interior ss:Color="#F8FAFC" ss:Pattern="Solid"/>
    <Borders>
      <Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
      <Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
      <Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
      <Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#E2E8F0"/>
    </Borders>
  </Style>
  <Style ss:ID="IdPill">
    <Alignment ss:Horizontal="Center" ss:Vertical="Center"/>
    <Font ss:FontName="Calibri" ss:Size="10.5" ss:Bold="1" ss:Color="#E55D00"/>
    <Interior ss:Color="#FFF3E0" ss:Pattern="Solid"/>
    <Borders>
      <Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#FED7AA"/>
      <Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#FED7AA"/>
      <Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#FED7AA"/>
      <Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#FED7AA"/>
    </Borders>
  </Style>
  <Style ss:ID="StatusEntered">
    <Alignment ss:Horizontal="Center" ss:Vertical="Center"/>
    <Font ss:FontName="Calibri" ss:Size="10.5" ss:Bold="1" ss:Color="#15803D"/>
    <Interior ss:Color="#DCFCE7" ss:Pattern="Solid"/>
    <Borders>
      <Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#BBF7D0"/>
      <Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#BBF7D0"/>
      <Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#BBF7D0"/>
      <Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#BBF7D0"/>
    </Borders>
  </Style>
  <Style ss:ID="StatusAwaiting">
    <Alignment ss:Horizontal="Center" ss:Vertical="Center"/>
    <Font ss:FontName="Calibri" ss:Size="10.5" ss:Bold="1" ss:Color="#B91C1C"/>
    <Interior ss:Color="#FEE2E2" ss:Pattern="Solid"/>
    <Borders>
      <Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#FECACA"/>
      <Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#FECACA"/>
      <Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#FECACA"/>
      <Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1" ss:Color="#FECACA"/>
    </Borders>
  </Style>
</Styles>''');

    if (config.includeSummary ||
        config.includeDemographics ||
        config.includeBranches ||
        config.includeDaily) {
      final summaryRows = <_ExcelRow>[
        _ExcelRow(
          height: 30,
          cells: [
            _ExcelCell.banner(
              'Kids Workshop 2026 — Official Data & Analytics Report',
              mergeAcross: 4,
            ),
          ],
        ),
        _ExcelRow(
          height: 22,
          cells: [
            _ExcelCell.metaLabel('Venue'),
            _ExcelCell.text(
              'Sant Nirankari Satsang Bhawan, Shalimar Bagh',
              mergeAcross: 3,
            ),
          ],
        ),
        _ExcelRow(
          height: 22,
          cells: [
            _ExcelCell.metaLabel('Filters'),
            _ExcelCell.text(
              'Status: ${config.statusFilterLabel} | Branch: ${config.branchFilterLabel}',
              mergeAcross: 3,
            ),
          ],
        ),
        _ExcelRow(
          height: 22,
          cells: [
            _ExcelCell.metaLabel('Generated At'),
            _ExcelCell.text(DateTime.now().toIso8601String(), mergeAcross: 3),
          ],
        ),
      ];

      if (config.includeSummary) {
        summaryRows.addAll([
          const _ExcelRow(height: 12, cells: []),
          _ExcelRow(
            height: 24,
            cells: [_ExcelCell.section('Summary Metrics', mergeAcross: 4)],
          ),
          _ExcelRow(
            height: 24,
            cells: [
              _ExcelCell.header('Metric'),
              _ExcelCell.header('Value'),
            ],
          ),
          ...List.generate(summary.kpis.length, (i) {
            final k = summary.kpis[i];
            final alt = i.isOdd;
            return _ExcelRow(
              height: 21,
              cells: [
                _ExcelCell.text(k.label, alt: alt),
                _ExcelCell.text(k.value, alt: alt),
              ],
            );
          }),
        ]);
      }

      if (config.includeDemographics) {
        summaryRows.addAll([
          const _ExcelRow(height: 12, cells: []),
          _ExcelRow(
            height: 24,
            cells: [_ExcelCell.section('Gender Distribution', mergeAcross: 4)],
          ),
          _ExcelRow(
            height: 24,
            cells: [
              _ExcelCell.header('Gender'),
              _ExcelCell.header('Count'),
              _ExcelCell.header('Percentage'),
            ],
          ),
          ...List.generate(summary.genderRows.length, (i) {
            final g = summary.genderRows[i];
            final alt = i.isOdd;
            return _ExcelRow(
              height: 21,
              cells: [
                _ExcelCell.text(g.label, alt: alt),
                _ExcelCell.number(g.count, alt: alt),
                _ExcelCell.text(g.percentage, alt: alt),
              ],
            );
          }),
          const _ExcelRow(height: 12, cells: []),
          _ExcelRow(
            height: 24,
            cells: [
              _ExcelCell.section('Age Group Distribution', mergeAcross: 4),
            ],
          ),
          _ExcelRow(
            height: 24,
            cells: [
              _ExcelCell.header('Age Group'),
              _ExcelCell.header('Wristband Color'),
              _ExcelCell.header('Registered'),
              _ExcelCell.header('Entered'),
            ],
          ),
          ...List.generate(summary.ageRows.length, (i) {
            final a = summary.ageRows[i];
            final alt = i.isOdd;
            return _ExcelRow(
              height: 21,
              cells: [
                _ExcelCell.text(a.label, alt: alt),
                _ExcelCell.text(a.bandName, alt: alt),
                _ExcelCell.number(a.registered, alt: alt),
                _ExcelCell.number(a.entered, alt: alt),
              ],
            );
          }),
        ]);
      }

      if (config.includeBranches) {
        summaryRows.addAll([
          const _ExcelRow(height: 12, cells: []),
          _ExcelRow(
            height: 24,
            cells: [
              _ExcelCell.section('Satsang Branch Breakdown', mergeAcross: 4),
            ],
          ),
          _ExcelRow(
            height: 24,
            cells: [
              _ExcelCell.header('Satsang Branch'),
              _ExcelCell.header('Registered'),
              _ExcelCell.header('Entered'),
              _ExcelCell.header('Awaiting Entry'),
              _ExcelCell.header('Entry Rate'),
            ],
          ),
          ...List.generate(summary.branchRows.length, (i) {
            final b = summary.branchRows[i];
            final alt = i.isOdd;
            return _ExcelRow(
              height: 21,
              cells: [
                _ExcelCell.text(b.branch, alt: alt),
                _ExcelCell.number(b.registered, alt: alt),
                _ExcelCell.number(b.entered, alt: alt),
                _ExcelCell.number(b.remaining, alt: alt),
                _ExcelCell.text(b.entryRate, alt: alt),
              ],
            );
          }),
        ]);
      }

      if (config.includeDaily) {
        summaryRows.addAll([
          const _ExcelRow(height: 12, cells: []),
          _ExcelRow(
            height: 24,
            cells: [
              _ExcelCell.section(
                'Daily Registrations (Last 7 Days)',
                mergeAcross: 4,
              ),
            ],
          ),
          _ExcelRow(
            height: 24,
            cells: [
              _ExcelCell.header('Date'),
              _ExcelCell.header('Registrations'),
            ],
          ),
          ...List.generate(summary.dailyRows.length, (i) {
            final d = summary.dailyRows[i];
            final alt = i.isOdd;
            return _ExcelRow(
              height: 21,
              cells: [
                _ExcelCell.text(d.dateLabel, alt: alt),
                _ExcelCell.number(d.count, alt: alt),
              ],
            );
          }),
        ]);
      }

      if (config.includeChildren) {
        summaryRows.addAll([
          const _ExcelRow(height: 14, cells: []),
          _ExcelRow(
            height: 24,
            cells: [
              _ExcelCell.section(
                'Children / Participants (${children.length})',
                mergeAcross: 12,
              ),
            ],
          ),
          ..._buildChildrenExcelRows(children),
        ]);
      }

      if (config.includeVolunteers) {
        summaryRows.addAll([
          const _ExcelRow(height: 14, cells: []),
          _ExcelRow(
            height: 24,
            cells: [
              _ExcelCell.section(
                'Volunteers / Sewadars (${volunteers.length})',
                mergeAcross: 7,
              ),
            ],
          ),
          ..._buildVolunteersExcelRows(children, volunteers),
        ]);
      }

      _writeWorksheet(
        buf,
        'Summary & Analytics',
        colWidths:
            (config.includeChildren || config.includeVolunteers)
                ? [190, 130, 110, 120, 130, 115, 145, 105, 180, 115, 155, 145, 155]
                : [190, 130, 110, 120, 110],
        rows: summaryRows,
      );
    }

    if (config.includeChildren) {
      _writeWorksheet(
        buf,
        'Children',
        colWidths: [150, 50, 75, 70, 125, 110, 140, 100, 180, 110, 155, 145, 155],
        rows: _buildChildrenExcelRows(children),
      );
    }

    if (config.includeVolunteers) {
      _writeWorksheet(
        buf,
        'Volunteers',
        colWidths: [155, 90, 50, 70, 130, 105, 185, 185, 105],
        rows: _buildVolunteersExcelRows(children, volunteers),
      );
    }

    buf.writeln('</Workbook>');
    return buf.toString();
  }

  /// Generates a rich, print-ready HTML report for printing or PDF saving.
  static String buildPrintableHtmlReport({
    required List<ChildModel> children,
    required List<Map<String, dynamic>> volunteers,
    AdminReportConfig config = const AdminReportConfig(),
  }) {
    final summary = _computeAnalytics(children, volunteers);
    final total = children.length;
    final enteredCount = children.where((c) => c.entryStatus).length;
    final entryPct =
        total > 0 ? (enteredCount / total * 100).toStringAsFixed(1) : '0.0';
    final now = DateTime.now();
    final generatedDate =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} '
        '${(now.hour % 12 == 0 ? 12 : now.hour % 12)}:${now.minute.toString().padLeft(2, '0')} ${now.hour < 12 ? 'AM' : 'PM'}';

    final bandHexColors = <String, String>{
      'Pink': '#E91E8C',
      'Red': '#E53935',
      'Green': '#43A047',
      'Yellow': '#EAB308',
      'Blue': '#1E88E5',
      'Purple': '#8E24AA',
    };

    final kpiColors = [
      '#4F46E5',
      '#F97B06',
      '#DC2626',
      '#16A34A',
      '#0D9488',
      '#8E24AA',
      '#2563EB',
      '#059669',
    ];

    final maxDaily = summary.dailyRows.isEmpty
        ? 1
        : summary.dailyRows
            .map((d) => d.count)
            .reduce((a, b) => a > b ? a : b)
            .clamp(1, 1000000);

    final buf = StringBuffer();

    buf.writeln('''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Kids Workshop 2026 - Official Report</title>
<style>
  @page { size: A4; margin: 12mm; }
  * { box-sizing: border-box; -webkit-print-color-adjust: exact !important; print-color-adjust: exact !important; }
  body {
    font-family: 'Segoe UI', Inter, Arial, sans-serif;
    color: #0F172A;
    background: #F1F5F9;
    margin: 0;
    padding: 24px;
    line-height: 1.45;
  }
  .page {
    max-width: 1020px;
    margin: 0 auto;
    background: #FFFFFF;
    border-radius: 18px;
    padding: 28px;
    box-shadow: 0 10px 30px rgba(15, 23, 42, 0.08);
  }
  .hero {
    background: linear-gradient(135deg, #FF8C00 0%, #F97B06 55%, #E55D00 100%);
    color: #FFFFFF;
    border-radius: 14px;
    padding: 22px 24px;
    margin-bottom: 22px;
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    gap: 16px;
  }
  .hero-badge {
    display: inline-block;
    background: rgba(255,255,255,0.22);
    border: 1px solid rgba(255,255,255,0.35);
    padding: 3px 10px;
    border-radius: 999px;
    font-size: 10px;
    font-weight: 700;
    letter-spacing: 1px;
    text-transform: uppercase;
    margin-bottom: 8px;
  }
  .hero h1 { margin: 0 0 4px 0; font-size: 24px; font-weight: 800; letter-spacing: -0.4px; }
  .hero-sub { font-size: 12.5px; opacity: 0.94; margin-bottom: 12px; }
  .meta-pills { display: flex; flex-wrap: wrap; gap: 8px; }
  .meta-pill {
    background: rgba(15, 23, 42, 0.18);
    padding: 4px 10px;
    border-radius: 8px;
    font-size: 11px;
    font-weight: 600;
  }
  .print-btn {
    background: #FFFFFF;
    color: #E55D00;
    border: none;
    border-radius: 10px;
    padding: 10px 16px;
    font-size: 12.5px;
    font-weight: 700;
    cursor: pointer;
    box-shadow: 0 4px 12px rgba(0,0,0,0.12);
    white-space: nowrap;
  }
  .section { margin-bottom: 22px; page-break-inside: avoid; }
  .section-head {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: 10px;
  }
  .section-title {
    font-size: 14.5px;
    font-weight: 800;
    color: #0F172A;
    border-left: 4px solid #F97B06;
    padding-left: 10px;
    margin: 0;
  }
  .section-count {
    font-size: 11.5px;
    font-weight: 600;
    color: #64748B;
    background: #F1F5F9;
    padding: 3px 10px;
    border-radius: 999px;
  }
  .kpi-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 12px;
    margin-bottom: 14px;
  }
  .kpi-card {
    background: #FFFDFB;
    border: 1px solid #E2E8F0;
    border-top: 3px solid #F97B06;
    border-radius: 10px;
    padding: 12px 14px;
  }
  .kpi-val {
    font-size: 21px;
    font-weight: 800;
    color: #0F172A;
    font-variant-numeric: tabular-nums;
  }
  .kpi-lbl { font-size: 11px; color: #64748B; font-weight: 600; margin-top: 2px; }
  .progress-banner {
    background: #0F172A;
    color: #FFFFFF;
    border-radius: 10px;
    padding: 12px 16px;
  }
  .progress-top { display: flex; justify-content: space-between; font-size: 12px; font-weight: 600; margin-bottom: 7px; }
  .progress-track {
    width: 100%;
    height: 8px;
    background: rgba(255,255,255,0.16);
    border-radius: 999px;
    overflow: hidden;
  }
  .progress-fill { height: 100%; background: #F97B06; border-radius: 999px; }
  .two-col { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 22px; }
  .card {
    border: 1px solid #E2E8F0;
    border-radius: 12px;
    padding: 14px;
    background: #FFFFFF;
  }
  table {
    width: 100%;
    border-collapse: separate;
    border-spacing: 0;
    border: 1px solid #E2E8F0;
    border-radius: 10px;
    overflow: hidden;
    font-size: 11.5px;
  }
  th {
    background: #0F172A;
    color: #FFFFFF;
    font-weight: 700;
    padding: 8px 10px;
    text-align: left;
    font-size: 11px;
    letter-spacing: 0.2px;
  }
  td {
    padding: 7px 10px;
    border-top: 1px solid #E2E8F0;
    color: #1E293B;
    vertical-align: middle;
  }
  tr:nth-child(even) td { background: #F8FAFC; }
  .mono { font-variant-numeric: tabular-nums; font-weight: 600; }
  .id-pill {
    display: inline-block;
    background: #FFF3E0;
    color: #E55D00;
    border: 1px solid #FED7AA;
    padding: 2px 7px;
    border-radius: 6px;
    font-weight: 700;
    font-size: 11px;
  }
  .status-pill {
    display: inline-block;
    padding: 2px 8px;
    border-radius: 999px;
    font-size: 10.5px;
    font-weight: 700;
  }
  .status-entered { background: #DCFCE7; color: #15803D; }
  .status-awaiting { background: #FEE2E2; color: #B91C1C; }
  .band-pill {
    display: inline-flex;
    align-items: center;
    gap: 5px;
    padding: 2px 8px;
    border-radius: 999px;
    font-size: 10.5px;
    font-weight: 700;
    background: #F1F5F9;
    color: #0F172A;
  }
  .dot { width: 8px; height: 8px; border-radius: 50%; display: inline-block; }
  .bar-bg { width: 100%; height: 7px; background: #E2E8F0; border-radius: 999px; overflow: hidden; }
  .bar-fg { height: 100%; border-radius: 999px; background: #0D9488; }
  .footer {
    margin-top: 24px;
    padding-top: 12px;
    border-top: 1px solid #E2E8F0;
    display: flex;
    justify-content: space-between;
    font-size: 11px;
    color: #64748B;
  }
  @media print {
    body { background: #FFFFFF; padding: 0; }
    .page { box-shadow: none; padding: 0; max-width: 100%; }
    .no-print { display: none !important; }
    table { page-break-inside: auto; }
    tr { page-break-inside: avoid; }
    .section { page-break-inside: auto; }
  }
</style>
</head>
<body>
<div class="page">
  <div class="hero">
    <div>
      <div class="hero-badge">Official Report • Sant Nirankari Mission</div>
      <h1>Kids Workshop 2026</h1>
      <div class="hero-sub">Dhan Nirankar Ji! Sant Nirankari Satsang Bhawan, Shalimar Bagh • 25 Dec 2026, 11:00 AM onwards</div>
      <div class="meta-pills">
        <span class="meta-pill">Status: ${_xmlEscape(config.statusFilterLabel)}</span>
        <span class="meta-pill">Branch: ${_xmlEscape(config.branchFilterLabel)}</span>
        <span class="meta-pill">Generated: ${_xmlEscape(generatedDate)}</span>
      </div>
    </div>
    <button class="print-btn no-print" onclick="window.print()">🖨️ Print / Save PDF</button>
  </div>''');

    if (config.includeSummary) {
      buf.writeln('''<div class="section">
  <div class="section-head">
    <h2 class="section-title">Summary Metrics</h2>
    <span class="section-count">$entryPct% Gate Check-In</span>
  </div>
  <div class="kpi-grid">''');
      for (var i = 0; i < summary.kpis.length; i++) {
        final k = summary.kpis[i];
        final accent = kpiColors[i % kpiColors.length];
        buf.writeln(
          '<div class="kpi-card" style="border-top-color: $accent;">'
          '<div class="kpi-val">${_xmlEscape(k.value)}</div>'
          '<div class="kpi-lbl">${_xmlEscape(k.label)}</div></div>',
        );
      }
      buf.writeln('''  </div>
  <div class="progress-banner">
    <div class="progress-top">
      <span>Satsang Bhawan Gate Check-In Progress</span>
      <span>$enteredCount / $total Welcomed ($entryPct%)</span>
    </div>
    <div class="progress-track"><div class="progress-fill" style="width: $entryPct%;"></div></div>
  </div>
</div>''');
    }

    if (config.includeDemographics) {
      buf.writeln('<div class="two-col">');
      buf.writeln('''<div class="card">
  <div class="section-head"><h2 class="section-title">Gender Distribution</h2></div>
  <table>
    <tr><th>Gender</th><th>Count</th><th>Share</th></tr>''');
      for (final g in summary.genderRows) {
        final color = g.label == 'Male'
            ? '#F97B06'
            : (g.label == 'Female' ? '#4F46E5' : '#64748B');
        buf.writeln(
          '<tr><td><span class="dot" style="background:$color;margin-right:6px;"></span>${_xmlEscape(g.label)}</td>'
          '<td class="mono">${g.count}</td>'
          '<td><div style="display:flex;align-items:center;gap:8px;"><div class="bar-bg"><div class="bar-fg" style="width:${_xmlEscape(g.percentage)};background:$color;"></div></div><span class="mono">${_xmlEscape(g.percentage)}</span></div></td></tr>',
        );
      }
      buf.writeln('</table></div>');

      buf.writeln('''<div class="card">
  <div class="section-head"><h2 class="section-title">Age Group &amp; Wristband Split</h2></div>
  <table>
    <tr><th>Age</th><th>Band</th><th>Reg.</th><th>Entered</th></tr>''');
      for (final a in summary.ageRows) {
        final hex = bandHexColors[a.bandName] ?? '#64748B';
        buf.writeln(
          '<tr><td class="mono">${_xmlEscape(a.label)}</td>'
          '<td><span class="band-pill"><span class="dot" style="background:$hex;"></span>${_xmlEscape(a.bandName)}</span></td>'
          '<td class="mono">${a.registered}</td>'
          '<td class="mono">${a.entered}</td></tr>',
        );
      }
      buf.writeln('</table></div></div>');
    }

    if (config.includeBranches) {
      buf.writeln('''<div class="section">
  <div class="section-head">
    <h2 class="section-title">Satsang Branch Breakdown</h2>
    <span class="section-count">${summary.branchRows.length} branches</span>
  </div>
  <table>
    <tr><th>Satsang Branch</th><th>Registered</th><th>Entered</th><th>Awaiting</th><th>Check-In Progress</th></tr>''');
      for (final b in summary.branchRows) {
        buf.writeln(
          '<tr><td><strong>${_xmlEscape(b.branch)}</strong></td>'
          '<td class="mono">${b.registered}</td>'
          '<td class="mono">${b.entered}</td>'
          '<td class="mono">${b.remaining}</td>'
          '<td><div style="display:flex;align-items:center;gap:8px;"><div class="bar-bg"><div class="bar-fg" style="width:${_xmlEscape(b.entryRate)};"></div></div><span class="mono">${_xmlEscape(b.entryRate)}</span></div></td></tr>',
        );
      }
      buf.writeln('</table></div>');
    }

    if (config.includeDaily) {
      buf.writeln('''<div class="section">
  <div class="section-head"><h2 class="section-title">Daily Registrations (Last 7 Days)</h2></div>
  <table>
    <tr><th>Date</th><th>Registrations</th><th>Trend</th></tr>''');
      for (final d in summary.dailyRows) {
        final barPct = (d.count / maxDaily * 100).round();
        buf.writeln(
          '<tr><td class="mono">${_xmlEscape(d.dateLabel)}</td>'
          '<td class="mono">${d.count}</td>'
          '<td style="width:55%;"><div class="bar-bg"><div class="bar-fg" style="width:$barPct%;background:#F97B06;"></div></div></td></tr>',
        );
      }
      buf.writeln('</table></div>');
    }

    if (config.includeChildren) {
      buf.writeln('''<div class="section">
  <div class="section-head">
    <h2 class="section-title">Children / Participants</h2>
    <span class="section-count">${children.length} records</span>
  </div>
  <table>
    <tr><th>Workshop ID</th><th>Child Name</th><th>Age</th><th>Gender</th><th>Satsang Branch</th><th>Parent</th><th>Phone</th><th>Status</th><th>Marked By</th></tr>''');
      for (final c in children) {
        final statusCls = c.entryStatus ? 'status-entered' : 'status-awaiting';
        final statusTxt = c.entryStatus ? 'Entered' : 'Awaiting Entry';
        buf.writeln(
          '<tr><td><span class="id-pill">${_xmlEscape(c.childId)}</span></td>'
          '<td><strong>${_xmlEscape(c.childName)}</strong></td>'
          '<td class="mono">${c.age}</td>'
          '<td>${_xmlEscape(c.gender ?? '')}</td>'
          '<td>${_xmlEscape(c.branchName ?? '')}</td>'
          '<td>${_xmlEscape(c.parentName)}</td>'
          '<td class="mono">${_xmlEscape(c.phone)}</td>'
          '<td><span class="status-pill $statusCls">$statusTxt</span></td>'
          '<td>${_xmlEscape(c.markedByVolunteerName ?? '—')}</td></tr>',
        );
      }
      buf.writeln('</table></div>');
    }

    if (config.includeVolunteers) {
      buf.writeln('''<div class="section">
  <div class="section-head">
    <h2 class="section-title">Volunteers / Sewadars</h2>
    <span class="section-count">${volunteers.length} sewadars</span>
  </div>
  <table>
    <tr><th>Full Name</th><th>Gate Status</th><th>Age</th><th>Gender</th><th>Satsang Branch</th><th>Phone</th><th>Email</th><th>Entries Marked</th></tr>''');
      for (final v in volunteers) {
        final phone = (v['phone_number'] ?? '').toString();
        final onDuty = v['is_on_duty'] == true;
        final markedCount = phone.isEmpty
            ? 0
            : children.where((c) => c.markedByVolunteerPhone == phone).length;
        buf.writeln(
          '<tr><td><strong>${_xmlEscape((v['full_name'] ?? '').toString())}</strong></td>'
          '<td><span class="status-pill ${onDuty ? 'status-entered' : 'status-awaiting'}">${onDuty ? 'On Gate' : 'Offline'}</span></td>'
          '<td class="mono">${_xmlEscape((v['age'] ?? '').toString())}</td>'
          '<td>${_xmlEscape((v['gender'] ?? '').toString())}</td>'
          '<td>${_xmlEscape((v['branch_name'] ?? '').toString())}</td>'
          '<td class="mono">${_xmlEscape(phone)}</td>'
          '<td>${_xmlEscape((v['email_address'] ?? '').toString())}</td>'
          '<td class="mono"><span class="status-pill status-entered">$markedCount</span></td></tr>',
        );
      }
      buf.writeln('</table></div>');
    }

    buf.writeln('''  <div class="footer">
    <span>© 2026 Kids Workshop • Sant Nirankari Satsang Bhawan, Shalimar Bagh</span>
    <span>Dhan Nirankar Ji 🙏</span>
  </div>
</div>
<script>window.onload = function() { window.print(); };</script>
</body></html>''');
    return buf.toString();
  }

  static void _writeWorksheet(
    StringBuffer buf,
    String name, {
    required List<double> colWidths,
    required List<_ExcelRow> rows,
  }) {
    buf.writeln('<Worksheet ss:Name="${_xmlEscape(name)}"><Table>');
    for (final width in colWidths) {
      buf.writeln('<Column ss:AutoFitWidth="0" ss:Width="$width"/>');
    }
    for (final row in rows) {
      final heightAttr = row.height != null ? ' ss:Height="${row.height}"' : '';
      buf.write('<Row$heightAttr>');
      for (final cell in row.cells) {
        final style = ' ss:StyleID="${cell.styleId}"';
        final merge =
            cell.mergeAcross > 0 ? ' ss:MergeAcross="${cell.mergeAcross}"' : '';
        final type = cell.isNumber ? 'Number' : 'String';
        buf.write(
          '<Cell$style$merge><Data ss:Type="$type">${_xmlEscape(cell.value)}</Data></Cell>',
        );
      }
      buf.writeln('</Row>');
    }
    buf.writeln('</Table></Worksheet>');
  }

  static String _csvCell(Object? value) {
    final text = (value ?? '').toString();
    if (text.contains(',') ||
        text.contains('"') ||
        text.contains('\n') ||
        text.contains('\r')) {
      return '"${text.replaceAll('"', '""')}"';
    }
    return text;
  }

  static List<_ExcelRow> _buildChildrenExcelRows(List<ChildModel> children) {
    return <_ExcelRow>[
      _ExcelRow(
        height: 26,
        cells: [
          _ExcelCell.header('Child Name'),
          _ExcelCell.header('Age'),
          _ExcelCell.header('Age Group'),
          _ExcelCell.header('Gender'),
          _ExcelCell.header('Satsang Branch'),
          _ExcelCell.header('Workshop ID'),
          _ExcelCell.header('Parent Name'),
          _ExcelCell.header('Phone'),
          _ExcelCell.header('Address'),
          _ExcelCell.header('Entry Status'),
          _ExcelCell.header('Entry Time'),
          _ExcelCell.header('Marked By (Sewadar)'),
          _ExcelCell.header('Registered At'),
        ],
      ),
      ...List.generate(children.length, (i) {
        final c = children[i];
        final alt = i.isOdd;
        return _ExcelRow(
          height: 22,
          cells: [
            _ExcelCell.text(c.childName, alt: alt),
            _ExcelCell.number(c.age, alt: alt),
            _ExcelCell.text(
              WorkshopConstants.ageGroupFor(c.age)?.label ?? '',
              alt: alt,
            ),
            _ExcelCell.text(c.gender ?? '', alt: alt),
            _ExcelCell.text(c.branchName ?? '', alt: alt),
            _ExcelCell.styled(c.childId, styleId: 'IdPill'),
            _ExcelCell.text(c.parentName, alt: alt),
            _ExcelCell.text(c.phone, alt: alt),
            _ExcelCell.text(c.address, alt: alt),
            _ExcelCell.styled(
              c.entryStatus ? 'Entered' : 'Awaiting Entry',
              styleId: c.entryStatus ? 'StatusEntered' : 'StatusAwaiting',
            ),
            _ExcelCell.text(c.entryTime?.toIso8601String() ?? '', alt: alt),
            _ExcelCell.text(c.markedByVolunteerName ?? '', alt: alt),
            _ExcelCell.text(c.createdAt.toIso8601String(), alt: alt),
          ],
        );
      }),
    ];
  }

  static List<_ExcelRow> _buildVolunteersExcelRows(
    List<ChildModel> children,
    List<Map<String, dynamic>> volunteers,
  ) {
    return <_ExcelRow>[
      _ExcelRow(
        height: 26,
        cells: [
          _ExcelCell.header('Full Name'),
          _ExcelCell.header('Gate Status'),
          _ExcelCell.header('Age'),
          _ExcelCell.header('Gender'),
          _ExcelCell.header('Satsang Branch'),
          _ExcelCell.header('Phone'),
          _ExcelCell.header('Email'),
          _ExcelCell.header('Address'),
          _ExcelCell.header('Entries Marked'),
        ],
      ),
      ...List.generate(volunteers.length, (i) {
        final v = volunteers[i];
        final alt = i.isOdd;
        final phone = (v['phone_number'] ?? '').toString();
        final onDuty = v['is_on_duty'] == true;
        final markedCount = phone.isEmpty
            ? 0
            : children.where((c) => c.markedByVolunteerPhone == phone).length;
        final ageVal = v['age'];
        return _ExcelRow(
          height: 22,
          cells: [
            _ExcelCell.text((v['full_name'] ?? '').toString(), alt: alt),
            _ExcelCell.styled(
              onDuty ? 'On Gate' : 'Offline',
              styleId: onDuty ? 'StatusEntered' : 'StatusAwaiting',
            ),
            ageVal is num
                ? _ExcelCell.number(ageVal, alt: alt)
                : _ExcelCell.text((ageVal ?? '').toString(), alt: alt),
            _ExcelCell.text((v['gender'] ?? '').toString(), alt: alt),
            _ExcelCell.text((v['branch_name'] ?? '').toString(), alt: alt),
            _ExcelCell.text(phone, alt: alt),
            _ExcelCell.text((v['email_address'] ?? '').toString(), alt: alt),
            _ExcelCell.text((v['address'] ?? '').toString(), alt: alt),
            _ExcelCell.number(markedCount, alt: alt),
          ],
        );
      }),
    ];
  }

  static String _xmlEscape(String input) {
    final sanitized = input.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '');
    return sanitized
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static _AnalyticsReport _computeAnalytics(
    List<ChildModel> children,
    List<Map<String, dynamic>> volunteers,
  ) {
    final total = children.length;
    final entered = children.where((c) => c.entryStatus).length;
    final remaining = total - entered;
    final entryRatePct =
        total > 0 ? '${(entered / total * 100).toStringAsFixed(1)}%' : '0.0%';
    final avgAge = total > 0
        ? (children.map((c) => c.age).reduce((a, b) => a + b) / total)
            .toStringAsFixed(1)
        : '0';

    final now = DateTime.now();
    final registeredToday = children
        .where(
          (c) =>
              c.createdAt.year == now.year &&
              c.createdAt.month == now.month &&
              c.createdAt.day == now.day,
        )
        .length;

    final activeGateSewadars =
        volunteers.where((v) => v['is_on_duty'] == true).length;

    final kpis = [
      (label: 'Total Registered Children', value: '$total'),
      (label: 'Entries Completed', value: '$entered'),
      (label: 'Awaiting Entry', value: '$remaining'),
      (label: 'Entry Rate', value: entryRatePct),
      (label: 'Average Age (yrs)', value: avgAge),
      (label: 'Registered Today', value: '$registeredToday'),
      (label: 'Total Volunteers / Sewadars', value: '${volunteers.length}'),
      (label: 'Active Gate Sewadars', value: '$activeGateSewadars'),
    ];

    final male = children.where((c) => c.gender == 'Male').length;
    final female = children.where((c) => c.gender == 'Female').length;
    final other = total - male - female;
    String pctOf(int count) =>
        total > 0 ? '${(count / total * 100).toStringAsFixed(1)}%' : '0.0%';

    final genderRows = [
      (label: 'Male', count: male, percentage: pctOf(male)),
      (label: 'Female', count: female, percentage: pctOf(female)),
      if (other > 0) (label: 'Other', count: other, percentage: pctOf(other)),
    ];

    final ageRows = WorkshopConstants.ageGroups.map((g) {
      final reg = children.where((c) => g.contains(c.age)).length;
      final ent =
          children.where((c) => g.contains(c.age) && c.entryStatus).length;
      return (
        label: g.label,
        bandName: g.bandName,
        registered: reg,
        entered: ent,
      );
    }).toList();

    final branchRegMap = <String, int>{};
    final branchEntMap = <String, int>{};
    for (final c in children) {
      final branch = (c.branchName != null && c.branchName!.isNotEmpty)
          ? c.branchName!
          : 'Unknown';
      branchRegMap[branch] = (branchRegMap[branch] ?? 0) + 1;
      if (c.entryStatus) {
        branchEntMap[branch] = (branchEntMap[branch] ?? 0) + 1;
      }
    }
    final sortedBranches = branchRegMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final branchRows = sortedBranches.map((e) {
      final reg = e.value;
      final ent = branchEntMap[e.key] ?? 0;
      final rem = reg - ent;
      final rate =
          reg > 0 ? '${(ent / reg * 100).toStringAsFixed(1)}%' : '0.0%';
      return (
        branch: e.key,
        registered: reg,
        entered: ent,
        remaining: rem,
        entryRate: rate,
      );
    }).toList();

    final dailyRows = <({String dateLabel, int count})>[];
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final count = children
          .where(
            (c) =>
                c.createdAt.year == day.year &&
                c.createdAt.month == day.month &&
                c.createdAt.day == day.day,
          )
          .length;
      dailyRows.add((
        dateLabel: '${day.day}/${day.month}/${day.year}',
        count: count,
      ));
    }

    return _AnalyticsReport(
      kpis: kpis,
      genderRows: genderRows,
      ageRows: ageRows,
      branchRows: branchRows,
      dailyRows: dailyRows,
    );
  }
}

class _ExcelRow {
  final double? height;
  final List<_ExcelCell> cells;

  const _ExcelRow({this.height, required this.cells});
}

class _ExcelCell {
  final String value;
  final bool isNumber;
  final String styleId;
  final int mergeAcross;

  const _ExcelCell._({
    required this.value,
    this.isNumber = false,
    this.styleId = 'Cell',
    this.mergeAcross = 0,
  });

  factory _ExcelCell.text(String v, {bool alt = false, int mergeAcross = 0}) =>
      _ExcelCell._(
        value: v,
        styleId: alt ? 'CellAlt' : 'Cell',
        mergeAcross: mergeAcross,
      );

  factory _ExcelCell.number(num v, {bool alt = false}) => _ExcelCell._(
        value: v.toString(),
        isNumber: true,
        styleId: alt ? 'CellAlt' : 'Cell',
      );

  factory _ExcelCell.header(String v) =>
      _ExcelCell._(value: v, styleId: 'TableHeader');

  factory _ExcelCell.banner(String v, {int mergeAcross = 0}) =>
      _ExcelCell._(value: v, styleId: 'Banner', mergeAcross: mergeAcross);

  factory _ExcelCell.section(String v, {int mergeAcross = 0}) =>
      _ExcelCell._(value: v, styleId: 'Section', mergeAcross: mergeAcross);

  factory _ExcelCell.metaLabel(String v) =>
      _ExcelCell._(value: v, styleId: 'MetaLabel');

  factory _ExcelCell.styled(String v, {required String styleId}) =>
      _ExcelCell._(value: v, styleId: styleId);
}

class _AnalyticsReport {
  final List<({String label, String value})> kpis;
  final List<({String label, int count, String percentage})> genderRows;
  final List<({String label, String bandName, int registered, int entered})>
      ageRows;
  final List<
      ({
        String branch,
        int registered,
        int entered,
        int remaining,
        String entryRate,
      })> branchRows;
  final List<({String dateLabel, int count})> dailyRows;

  const _AnalyticsReport({
    required this.kpis,
    required this.genderRows,
    required this.ageRows,
    required this.branchRows,
    required this.dailyRows,
  });
}
