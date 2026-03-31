import 'package:darwin_mobile_app/features/dashboard/presentation/views/dashboard_page.dart';
import 'package:darwin_mobile_app/features/reports/presentation/views/report_detail_page.dart';
import 'package:darwin_mobile_app/features/reports/presentation/views/report_history_page.dart';
import 'package:darwin_mobile_app/features/reports/presentation/views/report_import_page.dart';
import 'package:flutter/material.dart';

class DarwinHomeShell extends StatefulWidget {
  const DarwinHomeShell({super.key});

  @override
  State<DarwinHomeShell> createState() => _DarwinHomeShellState();
}

class _DarwinHomeShellState extends State<DarwinHomeShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      DashboardPage(
        onOpenReport: _openReportDetail,
        onJumpToImport: () {
          setState(() {
            _currentIndex = 2;
          });
        },
      ),
      ReportHistoryPage(onOpenReport: _openReportDetail),
      ReportImportPage(onOpenReport: _openReportDetail),
    ];

    return Scaffold(
      body: SelectionArea(
        child: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_open_outlined),
            selectedIcon: Icon(Icons.folder_rounded),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.upload_file_outlined),
            selectedIcon: Icon(Icons.upload_file_rounded),
            label: 'Import',
          ),
        ],
      ),
    );
  }

  Future<void> _openReportDetail(int reportId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportDetailPage(reportId: reportId),
      ),
    );
    if (!mounted) {
      return;
    }

    setState(() {
      _currentIndex = 1;
    });
  }
}
