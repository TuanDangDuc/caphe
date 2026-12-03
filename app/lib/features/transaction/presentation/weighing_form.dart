import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/app_scope.dart';
import '../../../services/weighing_calculator_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/formatters.dart';
import '../../partner/data/partner_api_service.dart';
import '../../partner/models/dealer.dart';
import '../data/transaction_repository.dart';
import '../models/weighing_ticket.dart';
import '../../../ui/widgets/price_board.dart';

class WeighingForm extends StatefulWidget {
  const WeighingForm({super.key, this.existing});

  final WeighingTicket? existing;

  @override
  State<WeighingForm> createState() => _WeighingFormState();
}

class _WeighingFormState extends State<WeighingForm> {
  final _calculator = WeighingCalculatorService();
  final tongCanController = TextEditingController();
  final soLuongBaoController = TextEditingController();
  final trongLuongBaoController = TextEditingController();
  final doAmController = TextEditingController();
  final doTapController = TextEditingController();
  final donGiaController = TextEditingController();
  final tenDaiLyController = TextEditingController();
  final kgTruThucTeController = TextEditingController();

  bool coTruBi = false;
  bool coDuDi = false;
  String loaiXuLy = 'KY_GUI';
  String? _formError;
  List<Dealer> _dealers = [];
  String _selectedDaiLyId = '';

  static const loaiOptions = <String, String>{
    'BAN_NGAY': 'Bán ngay',
    'KY_GUI': 'Ký gửi',
  };

  double get tongCan =>
      double.tryParse(tongCanController.text.trim().replaceAll(',', '.')) ?? 0;
  double get soLuongBao =>
      double.tryParse(soLuongBaoController.text.trim()) ?? 0;
  double get trongLuongBao =>
      double.tryParse(trongLuongBaoController.text.trim().replaceAll(',', '.')) ??
      0;
  double? get doAm {
    final raw = doAmController.text.trim();
    if (raw.isEmpty) return null;
    return double.tryParse(raw.replaceAll(',', '.'));
  }

  double get doTap =>
      double.tryParse(doTapController.text.trim().replaceAll(',', '.')) ?? 0;
  double get donGia =>
      double.tryParse(
            donGiaController.text.trim().replaceAll(',', '').replaceAll('.', ''),
          ) ??
          0;
  double? get kgTruThucTeOverride {
    if (!coDuDi) return null;
    final v = double.tryParse(
      kgTruThucTeController.text.trim().replaceAll(',', '.'),
    );
    return v;
  }

  WeighingCalculationResult? get _result {
    final moisture = doAm;
    if (tongCan <= 0 || moisture == null) return null;
    return _calculator.calculateWeighing(
      tongSoCanKg: tongCan,
      coTruBi: coTruBi,
      soLuongBao: soLuongBao,
      trongLuongVoBao: trongLuongBao,
      doAmDoDuoc: moisture,
      doTapDoDuoc: doTap,
      overrideActualDeductionKg: kgTruThucTeOverride,
      donGiaGiaoDich: donGia,
    );
  }

  String _fmtNum(double value) {
    if (value == value.roundToDouble()) return value.round().toString();
    return value.toString();
  }

  @override
  void initState() {
    super.initState();
    _loadDealers();
    final ticket = widget.existing;
    if (ticket == null) return;
    _selectedDaiLyId = ticket.daiLyId;
    tenDaiLyController.text = ticket.tenDaiLy;
    loaiXuLy = ticket.loaiXuLy;
    tongCanController.text = _fmtNum(ticket.tongSoCanKg);
    coTruBi = ticket.coTruBi;
    soLuongBaoController.text =
        ticket.soLuongBao > 0 ? _fmtNum(ticket.soLuongBao) : '';
    trongLuongBaoController.text =
        ticket.trongLuongVoBao > 0 ? _fmtNum(ticket.trongLuongVoBao) : '';
    doAmController.text = _fmtNum(ticket.doAmDoDuoc);
    doTapController.text =
        ticket.doTapDoDuoc > 0 ? _fmtNum(ticket.doTapDoDuoc) : '';
    donGiaController.text = ticket.donGiaGiaoDich.round().toString();
    coDuDi = ticket.coDuDiTruChuan;
    if (ticket.coDuDiTruChuan && ticket.soKyTruThucTe > 0) {
      kgTruThucTeController.text = _fmtNum(ticket.soKyTruThucTe);
    }
  }

  Future<void> _loadDealers() async {
    try {
      final dealers = await PartnerApiService().getDealers();
      if (!mounted) return;
      setState(() => _dealers = dealers);
    } catch (_) {}
  }

  String _resolveDaiLyId(String dealerName) {
    if (_selectedDaiLyId.isNotEmpty) return _selectedDaiLyId;
    final trimmed = dealerName.trim().toLowerCase();
    if (trimmed.isNotEmpty) {
      for (final d in _dealers) {
        if (d.tenDaiLy.trim().toLowerCase() == trimmed) {
          return d.id;
        }
      }
    }
    return widget.existing?.daiLyId ?? '';
  }

  @override
  void dispose() {
    tongCanController.dispose();
    soLuongBaoController.dispose();
    trongLuongBaoController.dispose();
    doAmController.dispose();
    doTapController.dispose();
    donGiaController.dispose();
    tenDaiLyController.dispose();
    kgTruThucTeController.dispose();
    super.dispose();
  }

  void _touch() {
    setState(() => _formError = null);
  }

  void _save() {
    if (tongCan <= 0) {
      setState(() => _formError = 'Nhập tổng cân (kg).');
      return;
    }
    if (doAm == null) {
      setState(() => _formError = 'Nhập độ ẩm (%).');
      return;
    }
    if (loaiXuLy == 'BAN_NGAY' && donGia <= 0) {
      setState(() => _formError = 'Nhập đơn giá (đ/kg).');
      return;
    }
    final result = _result;
    if (result == null) {
      setState(() => _formError = 'Nhập tổng cân (kg).');
      return;
    }
    if (!result.isMoistureInKettRange && kgTruThucTeOverride == null) {
      setState(
        () => _formError =
            'Độ ẩm ngoài bảng Kett — bật dư dị hoặc nhập kg trừ thỏa thuận.',
      );
      return;
    }
    setState(() => _formError = null);
    final existing = widget.existing;
    final dealerName = tenDaiLyController.text.trim();
    var seasonId = existing?.muaVuId ?? '';
    if (seasonId.isEmpty) {
      try {
        seasonId = AppScope.read(context).seasonId;
      } catch (_) {}
    }
    Navigator.pop(
      context,
      WeighingTicket(
        id: existing?.id ?? transactionRepo.generateId('pc'),
        muaVuId: seasonId,
        daiLyId: _resolveDaiLyId(dealerName),
        tenDaiLy: dealerName,
        tongSoCanKg: result.tongSoCanKg,
        coTruBi: result.coTruBi,
        soLuongBao: result.soLuongBao,
        trongLuongVoBao: result.trongLuongVoBao,
        doAmDoDuoc: result.doAmDoDuoc,
        doTapDoDuoc: result.doTapDoDuoc,
        khoiLuongTinhKg: result.khoiLuongTinhKg,
        soKyTruThucTe: result.soKyTruThucTe,
        coDuDiTruChuan: result.coDuDiTruChuan,
        khoiLuongThucNhanKg: result.khoiLuongThucNhanKg,
        donGiaGiaoDich: result.donGiaGiaoDich,
        thanhTien: result.thanhTien,
        loaiXuLy: loaiXuLy,
        ngayCan: existing?.ngayCan ?? DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .85),
        decoration: const BoxDecoration(
          color: surfaceLift,
          border: Border(top: BorderSide(color: hairline)),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: hairline,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.existing == null
                            ? 'Tạo phiếu cân'
                            : 'Sửa phiếu cân',
                        style: const TextStyle(
                          color: ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.close_rounded, color: muted),
                      tooltip: 'Đóng',
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Hệ thống tra bảng Kett II và trừ tạp — không tự tính trên form.',
                  style: TextStyle(color: muted, fontSize: 12.5),
                ),
                const SizedBox(height: 12),
                PriceBoard(
                  title: 'Giá tham khảo',
                  showOpenAll: true,
                  onPickPrice: (price) {
                    donGiaController.text = price.round().toString();
                    _touch();
                  },
                ),
                const SizedBox(height: 16),
                _label('Tên đại lý'),
                TextField(
                  controller: tenDaiLyController,
                  autocorrect: false,
                  smartDashesType: SmartDashesType.disabled,
                  smartQuotesType: SmartQuotesType.disabled,
                  onChanged: (_) {
                    if (_selectedDaiLyId.isNotEmpty) {
                      _selectedDaiLyId = '';
                    }
                  },
                  decoration: _dec('Vd: Đại lý Minh Phát'),
                  style: const TextStyle(color: ink, fontSize: 15),
                ),
                if (_dealers.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final dealer in _dealers)
                        ActionChip(
                          label: Text(
                            dealer.tenDaiLy,
                            style: const TextStyle(fontSize: 13, color: ink),
                          ),
                          backgroundColor: _selectedDaiLyId == dealer.id
                              ? claySoft
                              : sandTint,
                          side: BorderSide(
                            color: _selectedDaiLyId == dealer.id
                                ? clay
                                : hairline,
                          ),
                          onPressed: () {
                            setState(() {
                              _selectedDaiLyId = dealer.id;
                              tenDaiLyController.text = dealer.tenDaiLy;
                              _formError = null;
                            });
                          },
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                _label('Hình thức bán'),
                DropdownButtonFormField<String>(
                  initialValue: loaiXuLy,
                  decoration: _dec(''),
                  style: const TextStyle(color: ink, fontSize: 15),
                  items: loaiOptions.entries
                      .map(
                        (e) => DropdownMenuItem(value: e.key,
                          child: Text(e.value),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        loaiXuLy = v;
                        _formError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  loaiXuLy == 'BAN_NGAY'
                      ? 'Bán ngay: Lưu phiếu xong tự cộng thẳng tiền vào doanh thu vụ, không cần qua Chốt giá.'
                      : 'Ký gửi: Ghi nhận số kg gửi tại đại lý để chờ giá lên rồi chốt ở tab Chốt giá.',
                  style: const TextStyle(fontSize: 12, color: muted, height: 1.35),
                ),
                const SizedBox(height: 14),
                _label('Tổng cân (kg) *'),
                TextField(
                  controller: tongCanController,
                  style: const TextStyle(color: ink, fontSize: 15),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => _touch(),
                  decoration: _dec(
                    'Vd: 1300',
                    error: _formError == 'Nhập tổng cân (kg).',
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: sandTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Switch(
                        value: coTruBi,
                        activeThumbColor: clayDeep,
                        onChanged: (v) => setState(() => coTruBi = v),
                      ),
                      const Expanded(
                        child: Text(
                          'Trừ bì vỏ bao',
                          style: TextStyle(
                            color: ink,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (coTruBi) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Tổng bì = số bao × khối lượng mỗi bao (kg).',
                    style: TextStyle(fontSize: 12, color: muted, height: 1.35),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Số bao'),
                            TextField(
                              controller: soLuongBaoController,
                              style: const TextStyle(color: ink, fontSize: 15),
                              keyboardType: TextInputType.number,
                              onChanged: (_) => _touch(),
                              decoration: _dec('Vd: 12', suffix: 'bao'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Khối lượng vỏ/bao'),
                            TextField(
                              controller: trongLuongBaoController,
                              style: const TextStyle(color: ink, fontSize: 15),
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              onChanged: (_) => _touch(),
                              decoration: _dec('Vd: 0,5', suffix: 'kg/bao'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (tongCan > 0 && (soLuongBao > 0 || trongLuongBao > 0)) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Tổng trừ bì: ${(soLuongBao * trongLuongBao).toStringAsFixed(1)} kg',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: clay,
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Độ ẩm (%) *'),
                          TextField(
                            controller: doAmController,
                            style: const TextStyle(color: ink, fontSize: 15),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            autofillHints: const [],
                            onChanged: (_) => _touch(),
                            decoration: _dec(
                              'Bắt buộc',
                              error: _formError == 'Nhập độ ẩm (%).',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Tạp chất (%)'),
                          TextField(
                            controller: doTapController,
                            style: const TextStyle(color: ink, fontSize: 15),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => _touch(),
                            decoration: _dec('Vd: 0,5'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: sandTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Switch(
                        value: coDuDi,
                        activeThumbColor: clayDeep,
                        onChanged: (v) => setState(() => coDuDi = v),
                      ),
                      const Expanded(
                        child: Text(
                          'Dư dị / kg trừ thỏa thuận',
                          style: TextStyle(fontSize: 13.5, color: ink),
                        ),
                      ),
                    ],
                  ),
                ),
                if (coDuDi) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: kgTruThucTeController,
                    style: const TextStyle(color: ink, fontSize: 15),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => _touch(),
                    decoration: _dec('Vd: 50'),
                  ),
                ],
                const SizedBox(height: 14),
                _label(
                  loaiXuLy == 'BAN_NGAY'
                      ? 'Đơn giá bán ngay (đ/kg) *'
                      : 'Đơn giá tạm tính (đ/kg) — không bắt buộc',
                ),
                TextField(
                  controller: donGiaController,
                  style: const TextStyle(color: ink, fontSize: 15),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => _touch(),
                  decoration: _dec(
                    'Vd: 38000',
                    error: _formError == 'Nhập đơn giá (đ/kg).',
                  ),
                ),
                if (result != null) ...[
                  const SizedBox(height: 16),
                  _buildResult(result),
                  const SizedBox(height: 16),
                ],
                if (_formError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _formError!,
                    style: const TextStyle(fontSize: 12, color: statusRed),
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: clayDeep,
                      foregroundColor: surfaceLift,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      widget.existing == null
                          ? 'Lưu phiếu cân'
                          : 'Cập nhật phiếu cân',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResult(WeighingCalculationResult r) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: sandTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CHI TIẾT TÍNH',
            style: TextStyle(
              color: muted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tịnh = tổng cân − bì. Thực nhận = tịnh − kg trừ. Thành tiền = thực nhận × đơn giá.',
            style: TextStyle(fontSize: 10, color: muted, height: 1.35),
          ),
          const SizedBox(height: 10),
          _calcRow('Tổng cân', '${r.tongSoCanKg.toStringAsFixed(1)} kg'),
          if (r.coTruBi)
            _calcRow(
              'Trừ bì (${_fmtNum(r.soLuongBao)} bao × ${_fmtNum(r.trongLuongVoBao)} kg)',
              '−${r.tongBiKg.toStringAsFixed(1)} kg',
            ),
          _calcRow('Khối lượng tịnh', '${r.khoiLuongTinhKg.toStringAsFixed(1)} kg'),
          if (r.tyLeTruAmChuanPhanTram != null)
            _calcRow(
              'Trừ ẩm Kett',
              '−${r.soKyTruAmChuanKg.toStringAsFixed(1)} kg (${r.tyLeTruAmChuanPhanTram!.toStringAsFixed(2)}%)',
            )
          else if ((doAm ?? 0) >= 25)
            _calcRow('Trừ ẩm', 'Ngoài bảng tra', error: true),
          if (r.tyLeTruTapChuanPhanTram > 0)
            _calcRow(
              'Trừ tạp',
              '−${r.soKyTruTapChuanKg.toStringAsFixed(1)} kg',
            ),
          _calcRow(
            'Kg trừ thực tế',
            '${r.soKyTruThucTe.toStringAsFixed(1)} kg',
            highlight: r.coDuDiTruChuan,
          ),
          if (r.soKyLoiThemNhoThanQuenKg > 0)
            _calcRow(
              'Dư dị (lợi kg)',
              '+${r.soKyLoiThemNhoThanQuenKg.toStringAsFixed(1)} kg',
              highlight: true,
            ),
          const Divider(color: hairline, height: 16),
          _calcRow(
            'Khối lượng thực nhận',
            '${r.khoiLuongThucNhanKg.toStringAsFixed(1)} kg',
            bold: true,
          ),
          if (donGia > 0)
            _calcRow(
              'Thành tiền (${r.khoiLuongThucNhanKg.toStringAsFixed(1)} × ${formatCurrency(r.donGiaGiaoDich)})',
              '${formatCurrency(r.thanhTien)} đ',
              bold: true,
            ),
        ],
      ),
    );
  }

  Widget _calcRow(
    String label,
    String value, {
    bool highlight = false,
    bool error = false,
    bool bold = false,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(label,
                  style: const TextStyle(color: muted, fontSize: 11)),
            ),
            Text(
              value,
              style: TextStyle(
                color: error
                    ? statusRed
                    : bold
                        ? clayDeep
                        : highlight
                            ? olive
                            : ink,
                fontSize: bold ? 14 : 11,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text(
          text,
          style: const TextStyle(
            color: ink,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  InputDecoration _dec(String hint, {String? suffix, bool error = false}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: muted, fontSize: 13.5),
        suffixText: suffix,
        suffixStyle: const TextStyle(color: muted, fontSize: 12.5),
        filled: true,
        fillColor: surfaceLift,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: error ? statusRed : hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: error ? statusRed : hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: error ? statusRed : clay),
        ),
      );
}

