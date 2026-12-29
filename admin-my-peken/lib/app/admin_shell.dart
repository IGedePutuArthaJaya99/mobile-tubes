import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../features/kyc_approval/screens/kyc_approval_screen.dart';
import '../features/master_data/screens/master_data_screen.dart';
import 'admin_scope.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = AdminScope.of(context);
    final titles = ['Persetujuan Toko Baru', 'Master Data Pengguna & Toko'];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'MyPeken',
              style: TextStyle(color: AppColors.brand, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.brand.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Admin',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.brand),
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(26),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              titles[_index],
              style: const TextStyle(fontSize: 12, color: AppColors.gray, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),

      // buat ngatur pindah page pada verifikasi toko atau master data
      body: _index == 0 ? const KycApprovalScreen() : const MasterDataScreen(),
      bottomNavigationBar: NavigationBar(

        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),

        
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: state.pendingCount > 0,
              backgroundColor: AppColors.highlight,
              label: Text('${state.pendingCount}'),
              child: const Icon(Icons.verified_user_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: state.pendingCount > 0,
              backgroundColor: AppColors.highlight,
              label: Text('${state.pendingCount}'),
              child: const Icon(Icons.verified_user),
            ),
            label: 'Verifikasi Toko',
          ),
          const NavigationDestination(
            icon: Icon(Icons.manage_accounts_outlined),
            selectedIcon: Icon(Icons.manage_accounts),
            label: 'Master Data',
          ),
        ],
      ),
    );
  }
}
