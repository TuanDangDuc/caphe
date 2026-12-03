import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/app_scope.dart';
import '../../data/app_store.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/auth/auth_service.dart';
import '../../features/transaction/data/transaction_repository.dart';
import '../../services/app_repository.dart';
import '../../services/local_storage_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/money.dart';
import '../widgets/ui_kit.dart';
import 'close_season_screen.dart';
import 'compare_screen.dart';
import 'expense_ledger_screen.dart';
import 'harvest_hub_screen.dart';
import 'prices_screen.dart';
import 'production_screen.dart';
import 'settlement_table_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final season = store.season;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        const Text(
          'Cài đặt',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: ink,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Sổ tay nông hộ · Cà phê',
          style: TextStyle(fontSize: 13, color: muted),
        ),
        const SizedBox(height: 14),
        // ── Profile card ──────────────────────────────────────────────────────
        SurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: claySoft,
                  borderRadius: BorderRadius.circular(15),
                ),
                alignment: Alignment.center,
                child: Text(
                  store.farmerInitials,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: clayDeep,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.farmer,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${store.garden} · ${formatDecimal(season.dienTichHa, decimals: 1)} ha',
                      style: const TextStyle(fontSize: 12.5, color: muted),
                    ),
                    const SizedBox(height: 6),
                    const SoftPill(
                      label: 'Hộ nông dân',
                      icon: Icons.verified_user_outlined,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Chỉnh sửa thông tin',
                icon: const Icon(Icons.edit_outlined, size: 18, color: clay),
                onPressed: () => _openEditProfile(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // ── Hiển thị ──────────────────────────────────────────────────────────
        const SectionHeader(title: 'Hiển thị'),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: sandTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.text_fields_rounded,
                  size: 20, color: clayDeep),
            ),
            title: const Text(
              'Chế độ chữ to',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
            subtitle: const Text(
              'Phóng to chữ toàn ứng dụng cho bà con dễ đọc ngoài vườn',
              style: TextStyle(fontSize: 12.5, color: muted),
            ),
            value: store.largeTextMode,
            activeThumbColor: clayDeep,
            onChanged: store.setLargeTextMode,
          ),
        ),
        const SizedBox(height: 16),
        // ── Vụ mùa ───────────────────────────────────────────────────────────
        const SectionHeader(title: 'Vụ mùa'),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              _MenuTile(
                icon: Icons.eco_outlined,
                title: 'Theo dõi sinh trưởng vườn',
                caption: 'Sản lượng, chi phí và lịch sử vụ',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ProductionScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.agriculture_outlined,
                title: 'Thu hoạch & phơi sấy',
                caption: 'Các đợt hái, sấy và quy đổi',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const HarvestHubScreen(showBack: true),
                  ),
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.compare_arrows_rounded,
                title: 'So sánh mùa vụ',
                caption: 'Đối chiếu năng suất và lợi nhuận',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CompareScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.lock_clock_outlined,
                title: 'Khép vụ và mở vụ mới',
                caption: 'Chốt số liệu, sang năm canh tác',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CloseSeasonScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // ── Dữ liệu & sao lưu ────────────────────────────────────────────
        const SectionHeader(title: 'Dữ liệu & sao lưu'),
        SurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    store.isSynced
                        ? Icons.cloud_done_rounded
                        : store.isSyncing
                            ? Icons.sync_rounded
                            : Icons.cloud_upload_outlined,
                    size: 18,
                    color: store.isSynced ? olive : clay,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      store.backupState,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                store.lastBackupAt == null
                    ? 'Chưa có bản sao lưu trên máy chủ.'
                    : 'Lần cuối: ${formatDate(store.lastBackupAt!)} · ${formatClock(store.lastBackupAt!)}',
                style: const TextStyle(fontSize: 10, color: muted),
              ),
              const SizedBox(height: 10),
              GhostAction(
                label: store.isSyncing
                    ? 'Đang đồng bộ...'
                    : store.isSynced
                        ? 'Đã đồng bộ mới nhất'
                        : 'Đồng bộ ngay',
                icon: store.isSynced
                    ? Icons.check_circle_outline_rounded
                    : Icons.sync_rounded,
                onPressed: (store.isSyncing || store.isSynced)
                    ? null
                    : () async {
                        final sync = store.onSyncNow;
                        if (sync == null) return;
                        await sync();
                        if (!context.mounted) return;
                        showAppToast(
                          context,
                          store.isSynced
                              ? 'Đã đồng bộ dữ liệu với máy chủ.'
                              : store.backupState,
                          isError: !store.isSynced,
                        );
                      },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // ── Sổ sách ───────────────────────────────────────────────────────────
        const SectionHeader(title: 'Sổ sách'),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              _MenuTile(
                icon: Icons.menu_book_outlined,
                title: 'Sổ chi phí',
                caption: 'Toàn bộ khoản chi của vụ',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ExpenseLedgerScreen(showBack: true),
                  ),
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.trending_up_rounded,
                title: 'Giá cà phê',
                caption: 'Giá tham khảo theo vùng',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PricesScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.table_chart_outlined,
                title: 'Bảng quyết toán mùa',
                caption: 'Xem lại tổng thu – chi – lợi nhuận từng năm',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SettlementTableScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.switch_account_outlined,
                title: 'Đổi mùa vụ đang xem',
                caption: '${store.seasons.length} mùa vụ trong sổ',
                onTap: () {
                  showModalBottomSheet<void>(
                    context: context,
                    backgroundColor: surfaceLift,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    builder: (_) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
                            child: Text(
                              'Chọn mùa vụ',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                          ),
                          for (final item in store.seasons)
                            ListTile(
                              dense: true,
                              title: Text(
                                item.ten,
                                style: const TextStyle(fontSize: 13),
                              ),
                              trailing: item.id == store.seasonId
                                  ? const Icon(Icons.check_rounded,
                                      size: 18, color: clay)
                                  : null,
                              onTap: () {
                                store.selectSeason(item.id);
                                Navigator.pop(context);
                              },
                            ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // ── Tài khoản ─────────────────────────────────────────────────────────
        const SectionHeader(title: 'Tài khoản'),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              _MenuTile(
                icon: Icons.logout_rounded,
                title: 'Đăng xuất',
                caption: 'Xóa phiên đăng nhập trên thiết bị này',
                onTap: () => _confirmLogout(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // ── Giới thiệu ────────────────────────────────────────────────────────
        const SectionHeader(title: 'Giới thiệu'),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              _MenuTile(
                icon: Icons.info_outline_rounded,
                title: 'Về Sổ Cà Phê',
                caption: 'Phiên bản 1.0.0 · Dữ liệu lưu trên thiết bị',
                onTap: () {
                  showAppToast(
                    context,
                    'Sổ Cà Phê · Dữ liệu lưu trên thiết bị.',
                  );
                },
              ),
              const Divider(height: 1),
              _MenuTile(
                icon: Icons.help_outline_rounded,
                title: 'Hướng dẫn sử dụng nhanh',
                caption: '4 bước ghi sổ, cân cà và chốt giá cho nông hộ',
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('4 bước sử dụng Sổ Cà Phê'),
                      content: const Text(
                        '1. Vườn: Ghi lại từng khoản phân bón, thuốc, công hái.\n'
                        '2. Thu hoạch: Nhập số cân cà tươi, phơi sấy quy nhân.\n'
                        '3. Bán & chốt: Tạo phiếu cân giao đại lý và chốt giá bán.\n'
                        '4. Trang chủ: Xem tổng thu, chi, lợi nhuận thực tế cả vụ.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Đã hiểu'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'Sổ Cà Phê · 1.0.0',
            style: TextStyle(fontSize: 9.5, color: graphite),
          ),
        ),
      ],
    );
  }

  Future<void> _openEditProfile(BuildContext context) async {
    final store = AppScope.read(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: surfaceLift,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => AppScope(
        store: store,
        child: _EditProfileSheet(
          initialFarmer: store.farmer,
          initialGarden: store.garden,
          initialAreaHa: store.season.dienTichHa,
          initialTargetKg: store.season.mucTieuTuoiKg,
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bà con có chắc muốn đăng xuất khỏi ứng dụng?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: statusRed,
              foregroundColor: surfaceLift,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await AuthService.logout();
      for (final store in <LocalStorageStore>[
        SecureStorageLocalStore(),
        DurableLocalStore(),
      ]) {
        try {
          await store.remove(AppRepository.snapshotKey);
          await store.remove('caphe.farm.snapshot.v1');
        } catch (_) {}
      }
      try {
        await transactionRepo.clearLocal();
      } catch (_) {}
      if (context.mounted) {
        try {
          AppScope.read(context).replaceWith(AppStore.empty());
        } catch (_) {}
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const AuthScreen()),
          (route) => false,
        );
      }
    }
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.initialFarmer,
    required this.initialGarden,
    required this.initialAreaHa,
    required this.initialTargetKg,
  });

  final String initialFarmer;
  final String initialGarden;
  final double initialAreaHa;
  final double initialTargetKg;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _farmerCtrl;
  late final TextEditingController _gardenCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _targetCtrl;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _farmerCtrl = TextEditingController(text: widget.initialFarmer);
    _gardenCtrl = TextEditingController(text: widget.initialGarden);
    _areaCtrl = TextEditingController(
      text: widget.initialAreaHa > 0
          ? widget.initialAreaHa.toStringAsFixed(1).replaceAll('.0', '')
          : '',
    );
    _targetCtrl = TextEditingController(
      text: widget.initialTargetKg > 0
          ? widget.initialTargetKg.round().toString()
          : '',
    );
  }

  @override
  void dispose() {
    _farmerCtrl.dispose();
    _gardenCtrl.dispose();
    _areaCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  double? _parseArea(String raw) {
    final cleaned = raw.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  double? _parseTarget(String raw) {
    final cleaned = raw.trim().replaceAll('.', '').replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    AppScope.read(context).updateFarmerInfo(
      farmerName: _farmerCtrl.text,
      gardenName: _gardenCtrl.text,
      dienTichHa: _parseArea(_areaCtrl.text),
      mucTieuTuoiKg: _parseTarget(_targetCtrl.text),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Chỉnh sửa thông tin nông hộ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded,
                            size: 20, color: muted),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const _FieldLabel(label: 'Tên chủ hộ'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _farmerCtrl,
                    autocorrect: false,
                    smartDashesType: SmartDashesType.disabled,
                    smartQuotesType: SmartQuotesType.disabled,
                    style: const TextStyle(fontSize: 13, color: ink),
                    decoration: _inputDecoration(hint: 'Nhập tên chủ hộ'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Không được để trống'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  const _FieldLabel(label: 'Tên vườn'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _gardenCtrl,
                    autocorrect: false,
                    smartDashesType: SmartDashesType.disabled,
                    smartQuotesType: SmartQuotesType.disabled,
                    style: const TextStyle(fontSize: 13, color: ink),
                    decoration: _inputDecoration(hint: 'Nhập tên vườn'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Không được để trống'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _FieldLabel(label: 'Diện tích (ha)'),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _areaCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.,]'),
                                ),
                              ],
                              style: const TextStyle(fontSize: 13, color: ink),
                              decoration: _inputDecoration(hint: 'Vd: 2.5'),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return null;
                                final parsed = _parseArea(v);
                                if (parsed == null || parsed <= 0) {
                                  return 'Nhập > 0';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _FieldLabel(label: 'Mục tiêu tươi (kg)'),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _targetCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: const TextStyle(fontSize: 13, color: ink),
                              decoration: _inputDecoration(hint: 'Vd: 14000'),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return null;
                                final parsed = _parseTarget(v);
                                if (parsed == null || parsed <= 0) {
                                  return 'Nhập > 0';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: clayDeep,
                        foregroundColor: surfaceLift,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Lưu thay đổi',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: graphite),
      filled: true,
      fillColor: paper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: clay, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: statusRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: statusRed, width: 1.5),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: sandTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: clayDeep),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    caption,
                    style: const TextStyle(fontSize: 12.5, color: muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: graphite),
          ],
        ),
      ),
    );
  }
}
