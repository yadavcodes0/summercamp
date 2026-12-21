import 'package:flutter_test/flutter_test.dart';
import 'package:summer_camp/models/child_model.dart';
import 'package:summer_camp/services/admin_export_service.dart';

void main() {
  final sampleChildren = [
    ChildModel(
      id: '1',
      childId: 'KW2026-0001',
      childName: 'Aarav, Jr.',
      age: 8,
      parentName: 'Rajesh & Co <Test>',
      phone: '9876543210',
      address: 'Block A, Delhi',
      gender: 'Male',
      branchName: 'Shalimar Bagh',
      entryStatus: true,
      entryTime: DateTime(2026, 12, 25, 11, 15),
      markedByVolunteerName: 'Ragini Chhabra',
      markedByVolunteerPhone: '9999999999',
      createdAt: DateTime.now(),
    ),
    ChildModel(
      id: '2',
      childId: 'KW2026-0002',
      childName: 'Ananya Verma',
      age: 14,
      parentName: 'Sunita Verma',
      phone: '9876543211',
      address: 'Pitampura, Delhi',
      gender: 'Female',
      branchName: 'Pitampura',
      entryStatus: false,
      createdAt: DateTime.now(),
    ),
  ];

  final sampleVolunteers = [
    {
      'full_name': 'Ragini Chhabra',
      'age': 24,
      'gender': 'Female',
      'branch_name': 'Shalimar Bagh',
      'phone_number': '9999999999',
      'email_address': 'ragini@example.com',
      'address': 'Shalimar Bagh, Delhi',
      'is_on_duty': true,
    },
  ];

  test('buildReportCsv includes selected sections and escapes commas', () {
    final csv = AdminExportService.buildReportCsv(
      children: sampleChildren,
      volunteers: sampleVolunteers,
    );

    expect(csv, contains('SUMMARY METRICS'));
    expect(csv, contains('Total Registered Children,2'));
    expect(csv, contains('Entries Completed,1'));
    expect(csv, contains('Entry Rate,50.0%'));
    expect(csv, contains('GENDER DISTRIBUTION'));
    expect(csv, contains('AGE GROUP DISTRIBUTION'));
    expect(csv, contains('SATSANG BRANCH BREAKDOWN'));
    expect(csv, contains('CHILDREN / PARTICIPANTS'));
    expect(csv, contains('"Aarav, Jr."'));
    expect(csv, contains('VOLUNTEERS / SEWADARS'));
    expect(csv, contains('Ragini Chhabra'));
  });

  test('buildReportExcelXml respects section toggles and escapes XML', () {
    final xml = AdminExportService.buildReportExcelXml(
      children: sampleChildren,
      volunteers: sampleVolunteers,
      config: const AdminReportConfig(
        includeSummary: false,
        includeDemographics: false,
        includeBranches: false,
        includeDaily: false,
        includeChildren: true,
        includeVolunteers: false,
      ),
    );

    expect(xml, contains('<?mso-application progid="Excel.Sheet"?>'));
    expect(xml, isNot(contains('<Worksheet ss:Name="Summary &amp; Analytics">')));
    expect(xml, contains('<Worksheet ss:Name="Children">'));
    expect(xml, contains('<Column ss:AutoFitWidth="0" ss:Width="150.0"/>'));
    expect(xml, contains('ss:StyleID="StatusEntered"'));
    expect(xml, contains('ss:StyleID="StatusAwaiting"'));
    expect(xml, contains('ss:StyleID="IdPill"'));
    expect(xml, isNot(contains('<Worksheet ss:Name="Volunteers">')));
    expect(xml, contains('Rajesh &amp; Co &lt;Test&gt;'));
  });

  test('buildPrintableHtmlReport generates print-ready HTML', () {
    final html = AdminExportService.buildPrintableHtmlReport(
      children: sampleChildren,
      volunteers: sampleVolunteers,
    );

    expect(html, contains('Kids Workshop 2026'));
    expect(html, contains('window.print()'));
    expect(html, contains('KW2026-0001'));
    expect(html, contains('Ragini Chhabra'));
  });
}
