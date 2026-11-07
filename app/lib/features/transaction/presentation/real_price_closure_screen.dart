import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/pricing_simulation_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../data/transaction_mock_repository.dart';
import '../models/price_settlement.dart';

/// Chốt giá thật — `isSimulatedOnly: false` (chốt thử thuộc JOB3).
class RealPriceClosureScreen extends StatefulWidget {
  const RealPriceClosureScreen({super.key});

  @override
  State<RealPriceClosureScreen> createState() => _RealPriceClosureScreenState();
}

class _RealPriceClosureScreenState extends State<RealPriceClosureScreen> {
  static const _pricing = PricingSimulationService();

  final tonController = TextEditingController();
  final chotKgController = TextEditingController();
  final giaController = TextEditingController();
  final gocTruController = TextEditingController();
  final laiTruController = TextEditingController();
  final daiLyController = TextEditingController();

  PriceSimulationResult? _preview;

  @override
  void dispose() {
    tonController.dispose();
    chotKgController.dispose();
    giaController.dispose();
    gocTruController.dispose();
    laiTruController.dispose();
    daiLyController.dispose();
    super.dispose();
  }

  double _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '')) ?? 0;

  void _recalc() {
    final chotKg = _parse(chotKgController.text);
    final gia = _parse(giaController.text);
    if (chotKg <= 0 || gia <= 0) {
      setState(() => _preview = null);
      return;
    }
    setState(() {
      _preview = _pricing.simulatePriceClosure(
        khoiLuongTonHienTaiKg: _parse(tonController.text),
        khoiLuongChotKg: chotKg,
        donGiaDaiLyChot: gia,
        tienGocCanTru: _parse(gocTruController.text),
        tienLaiPhatSinh: _parse(laiTruController.text),
        isSimulatedOnly: false,
      );
    });
  }

  void _fillKgFromWeighing() {
    final kg = transactionRepo.totalGreenBeanKgSold();
    if (kg <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa có phiếu cân để lấy tồn kg.')),
      );
      return;
    }
    tonController.text = kg.toStringAsFixed(0);
    _recalc();
  }

  void _save() {
    _recalc();
    final result = _preview;
    if (result == null || result.khoiLuongChotKg <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kiểm tra kg chốt và đơn giá.')),
      );
      return;
    }
    transactionRepo.addSettlement(
      PriceSettlement(
        id: transactionRepo.generateId('cg'),
        daiLyId: 'dl-001',
        muaVuId: 'mv-001',
        tenDaiLy: daiLyController.text.trim(),
        khoiLuongChotKg: result.khoiLuongChotKg,
        donGiaDaiLyChot: result.donGiaDaiLyChot,
        tongTienBan: result.tongTienBan,
        tienGocCanTru: result.tienGocCanTru,
        tienLaiPhatSinh: result.tienLaiPhatSinh,
        tienThucLinh: result.tienThucLinh,
        ngayChot: result.ngayChot,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu phiếu chốt giá thật.')),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final settlements = transactionRepo.getSettlements();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text(
          'Chốt giá với đại lý (không phải chốt thử). Số tiền tính qua quy trình chuẩn.',
          style: TextStyle(fontSize: 11, color: muted, height: 1.45),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _fillKgFromWeighing,
          icon: const Icon(Icons.inventory_2_outlined, size: 18),
          label: const Text('Lấy tồn kg từ phiếu cân'),
          style: OutlinedButton.styleFrom(
            foregroundColor: clayDeep,
            side: const BorderSide(color: hairline),
          ),
        ),
        const SizedBox(height: 14),
        _field(
          label: 'Tên đại lý',
          controller: daiLyController,
          hint: 'Vd: Đại lý Minh Phát',
          isNumeric: false,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _field(
                label: 'Tồn trước chốt (kg)',
                controller: tonController,
                hint: 'Vd: 1240',
                decimal: true,
                onChanged: (_) => _recalc(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(
                label: 'Kg chốt',
                controller: chotKgController,
                hint: 'Vd: 1100',
                decimal: true,
                onChanged: (_) => _recalc(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _field(
          label: 'Đơn giá chốt (đ/kg)',
          controller: giaController,
          hint: 'Vd: 38500',
          onChanged: (_) => _recalc(),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _field(
                label: 'Trừ gốc ứng (đ)',
                controller: gocTruController,
                hint: 'Vd: 12000000',
                onChanged: (_) => _recalc(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(
                label: 'Trừ lãi (đ)',
                controller: laiTruController,
                hint: 'Vd: 288000',
                onChanged: (_) => _recalc(),
              ),
            ),
          ],
        ),
        if (_preview != null) ...[
          const SizedBox(height: 14),
          _resultCard(_preview!),
        ],
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: clayDeep,
              foregroundColor: surfaceLift,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Lưu chốt giá thật'),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Đã chốt trong vụ',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ink),
        ),
        const SizedBox(height: 8),
        if (settlements.isEmpty)
          const Text('Chưa có phiếu chốt.', style: TextStyle(color: muted, fontSize: 11))
        else
          for (final s in settlements) ...[
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: surfaceLift,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: hairline),
              ),
              child: ListTile(
                title: Text(s.tenDaiLy,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                subtitle: Text(
                  '${s.khoiLuongChotKg.toStringAsFixed(0)} kg · ${formatCurrency(s.tienThucLinh)} đ thực lĩnh',
                  style: const TextStyle(fontSize: 10.5, color: muted),
                ),
              ),
            ),
          ],
      ],
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    String? hint,
    bool isNumeric = true,
    bool decimal = false,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: ink)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: isNumeric
              ? TextInputType.numberWithOptions(decimal: decimal)
              : TextInputType.text,
          inputFormatters: isNumeric
              ? [
                  if (decimal)
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))
                  else
                    FilteringTextInputFormatter.digitsOnly,
                ]
              : null,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: muted, fontSize: 11),
            filled: true,
            fillColor: surfaceLift,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: hairline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: hairline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: clay),
            ),
          ),
        ),
      ],
    );
  }

  Widget _resultCard(PriceSimulationResult r) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: sandTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hairline),
      ),
      child: Column(
        children: [
          _row('Tổng tiền bán', '${formatCurrency(r.tongTienBan)} đ'),
          _row('Khấu trừ', '−${formatCurrency(r.tongKhauTruCongNo)} đ'),
          const Divider(height: 16),
          _row('Thực lĩnh', '${formatCurrency(r.tienThucLinh)} đ', bold: true),
          if (r.khoiLuongTonConLaiKg > 0)
            _row('Tồn còn', '${r.khoiLuongTonConLaiKg.toStringAsFixed(1)} kg'),
        ],
      ),
    );
  }

  Widget _row(String l, String v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l, style: const TextStyle(fontSize: 11, color: muted)),
            Text(v,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  color: bold ? clayDeep : ink,
                )),
          ],
        ),
      );
}
