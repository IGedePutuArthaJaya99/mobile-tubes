import 'package:flutter/material.dart';
import '../../../app/admin_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/kyc_request.dart';
import 'kyc_detail_screen.dart';

class KycApprovalScreen extends StatefulWidget {
  const KycApprovalScreen({super.key});

  @override
  State<KycApprovalScreen> createState() => _KycApprovalScreenState();
}

class _KycApprovalScreenState extends State<KycApprovalScreen> {
  String _statusFilter = 'semua';
  String _regionFilter = kSarbagitaFilter.first;
  Stream<List<KycRequest>>? _kycStream;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AdminScope.of(context);
    if (state.isFirebaseReady && _kycStream == null) {
      _kycStream = state.service.watchKycList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AdminScope.of(context);
    if (_kycStream == null) return _buildBody(state.kycList);

    return StreamBuilder<List<KycRequest>>(
      stream: _kycStream,
      initialData: state.kycList,
      builder: (_, snapshot) => _buildBody(snapshot.data ?? state.kycList),
    );
  }

  Widget _buildBody(List<KycRequest> all) {
    final pending = all.where((k) => k.status == KycStatus.pending).length;
    final approved = all.where((k) => k.status == KycStatus.approved).length;
    final rejected = all.where((k) => k.status == KycStatus.rejected).length;

    final filtered = all.where((k) {
      final statusOk = _statusFilter == 'semua' || k.status.name == _statusFilter;
      final regionOk =
          _regionFilter == kSarbagitaFilter.first || k.kabupaten == _regionFilter;
      return statusOk && regionOk;
    }).toList();

    final statusTabs = [
      ('semua', 'Semua (${all.length})'),
      ('pending', 'Menunggu ($pending)'),
      ('approved', 'Disetujui ($approved)'),
      ('rejected', 'Ditolak ($rejected)'),
    ];

    return Column(


      // tanda "Semua","Menunggu","Disetujui","Ditolak"
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: statusTabs.map((t) {
                    final active = _statusFilter == t.$1;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(t.$2, style: const TextStyle(fontSize: 12)),
                        selected: active,
                        selectedColor: AppColors.brand.withValues(alpha: 0.16),
                        onSelected: (_) => setState(() => _statusFilter = t.$1),
                      ),
                    );
                  }).toList(),
                ),
              ),



        // Tanda Lokasi "Semua Wilayah"
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: ValueKey(_regionFilter),
                initialValue: _regionFilter,
                isExpanded: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.location_on_outlined, size: 18, color: AppColors.brand),
                  isDense: true,
                ),
                items: kSarbagitaFilter
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _regionFilter = v);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const EmptyView(
                  icon: Icons.verified_user_outlined,
                  message: 'Tidak ada pengajuan toko pada filter ini.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _KycCard(req: filtered[i]),
                ),
        ),
      ],
    );
  }
}

class _KycCard extends StatelessWidget {
  const _KycCard({required this.req});

  final KycRequest req;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () {
      ScaffoldMessenger.of(context).clearSnackBars();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => KycDetailScreen(kycId: req.id)),
      );
    },

    // NAMA TOKO 
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                req.namaToko,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),


      // STATUS DISETUJUI, DITOLAK, ATAU MENUNGGU
            StatusBadge(status: req.status.name),
          ],
        ),



      // Nama pemilik, Username. ALAMAT
        const SizedBox(height: 4),
        Text(
          '${req.namaPemilik} (@${req.ownerUsername}) · ${req.kabupaten}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.gray),
        ),
        const SizedBox(height: 8),



        // DI ajukan tanggal
        Row(
          children: [
            Expanded(
              child: Text(
                'Diajukan: ${req.createdAt.isNotEmpty ? req.createdAt : '-'}',
                style: const TextStyle(fontSize: 11, color: AppColors.gray),
              ),
            ),
            const Text(
              'Tinjau Detail',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.brand,
              ),
            ),
            const Icon(Icons.chevron_right, size: 16, color: AppColors.brand),
          ],
        ),
      ],
    ),
  );
}
