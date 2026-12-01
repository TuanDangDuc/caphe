import 'package:caphe_app/data/app_store.dart';
import 'package:caphe_app/features/transaction/data/transaction_api.dart';
import 'package:caphe_app/features/transaction/data/transaction_repository.dart';
import 'package:caphe_app/features/transaction/models/closure_source.dart';
import 'package:caphe_app/features/transaction/models/price_settlement.dart';
import 'package:caphe_app/features/transaction/models/season_settlement_snapshot.dart';
import 'package:caphe_app/features/transaction/models/weighing_ticket.dart';
import 'package:caphe_app/services/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('KettBaremCacheService', () {
    test('caches 101 Kett II points (15.0 to 25.0) and looks up in 0ms',
        () async {
      final store = MemoryLocalStore();
      final cache = KettBaremCacheService(store: store);

      expect(cache.getAllEntries().length, 101);
      expect(cache.lookupDeductionPercent(15.0), 0.00);
      expect(cache.lookupDeductionPercent(16.0), 1.13);
      expect(cache.lookupDeductionPercent(18.5), 4.41);
      expect(cache.lookupDeductionPercent(25.0), 19.47);
      expect(cache.lookupDeductionPercent(25.1), isNull);

      await cache.initialize();
      final raw = await store.readJsonList(KettBaremCacheService.storageKey);
      expect(raw, isNotNull);
      expect(raw!.length, 101);
    });
  });

  group('WeighingCalculatorService (UC4)', () {
    test('calculates net weight, Kett II, impurity > 1%, and friendliness override',
        () {
      final calculator = WeighingCalculatorService();

      // 1000kg gross, 10 bags * 0.5kg = 5kg tare -> 995kg net
      // Moisture 18.0% -> Kett II deduction 3.67%
      // Impurity 2.5% -> exceeds 1.0% by 1.5%
      // Standard total deduction % = 3.67% + 1.5% = 5.17% -> 51.4415 kg
      // Override moisture to 17.5% (2.96%) and impurity to 1.0% (0%) -> 29.452 kg
      final result = calculator.calculateWeighing(
        tongSoCanKg: 1000,
        coTruBi: true,
        soLuongBao: 10,
        trongLuongVoBao: 0.5,
        doAmDoDuoc: 18.0,
        doTapDoDuoc: 2.5,
        overrideMoisture: 17.5,
        overrideImpurity: 1.0,
        donGiaGiaoDich: 120000,
      );

      expect(result.khoiLuongTinhKg, 995.0);
      expect(result.tyLeTruAmChuanPhanTram, 3.67);
      expect(result.tyLeTruTapChuanPhanTram, 1.5);
      expect(result.soKyTruChuanBao, closeTo(51.4415, 0.001));
      expect(result.coDuDiTruChuan, isTrue);
      expect(result.soKyTruThucTe, closeTo(29.452, 0.001));
      expect(result.soKyLoiThemNhoThanQuenKg, closeTo(21.9895, 0.001));
      expect(result.khoiLuongThucNhanKg, closeTo(965.548, 0.001));
    });

    test('optimizes drying blend to reduce progressive Kett II penalty', () {
      final calculator = WeighingCalculatorService();
      final blend = calculator.optimizeDryingBlend(
        lotAWeightKg: 500,
        lotAMoisture: 14.0, // 0% deduction
        lotBWeightKg: 500,
        lotBMoisture: 22.0, // 11.13% deduction on 500kg = 55.65kg
      );

      // Blended: 1000kg at 18.0% -> 3.67% on 1000kg = 36.70kg
      expect(blend.blendedMoisture, 18.0);
      expect(blend.separateDeductionKg, closeTo(55.65, 0.01));
      expect(blend.blendedDeductionKg, closeTo(36.70, 0.01));
      expect(blend.savedWeightKg, closeTo(18.95, 0.01));
    });
  });

  group('PricingSimulationService (UC2, UC3)', () {
    test('simulates price closure with 0% and monthly interest loans in RAM',
        () {
      const pricing = PricingSimulationService();
      final loans = [
        AdvanceLoanRecord(
          id: 'loan-1',
          daiLyId: 'dl-1',
          loaiUng: 'Tiền mặt',
          soTienGoc: 10000000,
          laiSuatThoaThuan: 1.5, // 1.5% / tháng
          ngayUng: DateTime(2025, 9, 1),
          duNoConLai: 10000000,
        ),
        AdvanceLoanRecord(
          id: 'loan-2',
          daiLyId: 'dl-1',
          loaiUng: 'Phân bón (mối quen 0%)',
          soTienGoc: 5000000,
          laiSuatThoaThuan: 0.0,
          ngayUng: DateTime(2025, 9, 1),
          duNoConLai: 5000000,
        ),
      ];

      // 60 days = 2 months -> interest on loan-1 = 10,000,000 * 1.5% * 2 = 300,000
      final sim = pricing.simulatePriceClosure(
        khoiLuongTonHienTaiKg: 1000,
        khoiLuongChotKg: 500,
        donGiaDaiLyChot: 110000,
        loans: loans,
        ngayChot: DateTime(2025, 10, 31),
      );

      expect(sim.tongTienBan, 55000000);
      expect(sim.tienGocCanTru, 15000000);
      expect(sim.tienLaiPhatSinh, closeTo(300000, 1));
      expect(sim.tienThucLinh, closeTo(39700000, 1));
      expect(sim.khoiLuongTonConLaiKg, 500);

      final breakEven = pricing.calculateDynamicBreakEvenPrice(
        baseBreakEvenPricePerKg: 40000,
        consignedWeightKg: 1000,
        loans: loans,
        monthsAhead: 2,
        asOfDate: DateTime(2025, 10, 31),
      );
      expect(breakEven.monthlyInterestBurnAmount, 150000);
      expect(breakEven.monthlyBreakEvenIncreasePerKg, 150);
    });

    test('caps deducted principal when sales revenue minus interest falls short',
        () {
      const pricing = PricingSimulationService();
      final loans = [
        AdvanceLoanRecord(
          id: 'loan-big',
          daiLyId: 'dl-1',
          loaiUng: 'Tiền mặt',
          soTienGoc: 50000000,
          laiSuatThoaThuan: 1.0,
          ngayUng: DateTime(2025, 9, 1),
          duNoConLai: 50000000,
        ),
      ];

      // 60 days = 2 months -> interest = 50,000,000 * 1% * 2 = 1,000,000
      // Revenue = 10,000,000 -> max principal deductible = 9,000,000
      final sim = pricing.simulatePriceClosure(
        khoiLuongTonHienTaiKg: 500,
        khoiLuongChotKg: 100,
        donGiaDaiLyChot: 100000,
        loans: loans,
        ngayChot: DateTime(2025, 10, 31),
      );

      expect(sim.tongTienBan, 10000000);
      expect(sim.tienLaiPhatSinh, closeTo(1000000, 1));
      expect(sim.tienGocCanTru, closeTo(9000000, 1));
      expect(sim.tienThucLinh, closeTo(0, 1));
      expect(sim.duNoGocConLaiSauChot, closeTo(41000000, 1));
    });
  });

  group('ExpenseOfflineQueueService (UC1 Offline Queue)', () {
    test('enqueues offline expenses and syncs when online', () async {
      final queue = ExpenseOfflineQueueService();
      await queue.enqueue(
        ExpenseRecordDraft(
          muaVuId: 'mv-2025',
          giaiDoanSinhTruong: FarmingStage.bonPhanDot2.label,
          hangMucChiPhi: 'Phân NPK',
          soTien: 4500000,
          ngayGhiNhan: DateTime(2025, 10, 18),
        ),
      );

      expect((await queue.getUnsyncedItems()).length, 1);

      final summary = await queue.syncPending(
        uploader: (payload) async => 'server-id-001',
      );
      expect(summary.syncedCount, 1);
      expect(summary.remainingPendingCount, 0);
    });
  });

  group('FarmingCycleAndSettlementService (UC1, UC5, UC6, Market Alert)', () {
    test('calculates shrinkage, season settlement, and price alert', () {
      const service = FarmingCycleAndSettlementService();

      final shrinkage = service.analyzeShrinkage(
        freshWeightKg: 4400,
        greenBeanWeightKg: 1000,
        previousYearK: 4.6,
      );
      expect(shrinkage.conversionRatioK, closeTo(4.4, 0.001));
      expect(shrinkage.deltaK, closeTo(-0.2, 0.001));

      final settlement = service.calculateSeasonSettlement(
        expenseAmounts: [20000000, 15000000],
        accruedLoanInterest: 1000000,
        totalGreenBeanKg: 1000,
        realizedRevenue: 80000000,
        unsoldInventoryKg: 200,
        localReferencePricePerKg: 115000,
      );
      expect(settlement.totalAllInCost, 36000000);
      expect(settlement.breakEvenPricePerKg, 36000);
      expect(settlement.unsoldInventoryValuation, 23000000);
      expect(settlement.estimatedTotalNetProfit, 67000000);

      final alert = service.evaluatePriceAlert(
        regionName: 'Đắk Lắk',
        currentPricePerKg: 122000,
        targetAlertPricePerKg: 120000,
      );
      expect(alert.shouldTriggerAlert, isTrue);
      expect(alert.surplusPerKg, 2000);
    });
  });

  group('TransactionRepository local persist', () {
    WeighingTicket ticket() => WeighingTicket(
          id: 'pc-test',
          muaVuId: 'mv-001',
          daiLyId: 'dl-001',
          tenDaiLy: 'Đại lý test',
          tongSoCanKg: 1000,
          doAmDoDuoc: 18,
          khoiLuongThucNhanKg: 960,
          donGiaGiaoDich: 38000,
          thanhTien: 36480000,
          ngayCan: DateTime(2025, 10, 31),
        );

    PriceSettlement settlement() => PriceSettlement(
          id: 'cg-test',
          daiLyId: 'dl-001',
          muaVuId: 'mv-001',
          tenDaiLy: 'Đại lý test',
          khoiLuongChotKg: 500,
          donGiaDaiLyChot: 38500,
          tongTienBan: 19250000,
          tienThucLinh: 18000000,
          ngayChot: DateTime(2025, 11, 1),
        );

    test('starts empty without sample tickets', () async {
      final repo = TransactionRepository(store: MemoryLocalStore());
      await repo.load();
      expect(repo.getTickets(), isEmpty);
      expect(repo.getSettlements(), isEmpty);
      expect(repo.getSeasonSettlements(), isEmpty);
    });

    test('survives reload from the same local store', () async {
      final store = MemoryLocalStore();
      final writer = TransactionRepository(store: store);
      await writer.load();
      await writer.addTicket(ticket());
      await writer.addSettlement(settlement());

      final reader = TransactionRepository(store: store);
      await reader.load();
      expect(reader.getTickets(), hasLength(1));
      expect(reader.getTickets().first.tenDaiLy, 'Đại lý test');
      expect(reader.getTickets().first.khoiLuongThucNhanKg, 960);
      expect(reader.getSettlements(), hasLength(1));
      expect(reader.getSettlements().first.tienThucLinh, 18000000);
    });

    test('delete is persisted', () async {
      final store = MemoryLocalStore();
      final writer = TransactionRepository(store: store);
      await writer.addTicket(ticket());
      await writer.deleteTicket('pc-test');

      final reader = TransactionRepository(store: store);
      await reader.load();
      expect(reader.getTickets(), isEmpty);
    });

    test('pulls tickets that exist on server but not on device', () async {
      final store = MemoryLocalStore();
      final remote = MemoryTransactionApi(
        tickets: [ticket().copyWith(id: 'server-pc')],
        dealers: const [DealerRef(id: 'dl-1', tenDaiLy: 'Đại lý test')],
        seasonIds: const ['mv-1'],
      );
      final repo = TransactionRepository(store: store, remote: remote);
      await repo.load();
      expect(repo.getTickets(), isEmpty);

      await repo.syncNow();
      expect(repo.getTickets().map((t) => t.id), contains('server-pc'));

      final reader = TransactionRepository(store: store);
      await reader.load();
      expect(reader.getTickets().map((t) => t.id), contains('server-pc'));
    });

    test('deleted tickets are not pulled back from the server', () async {
      final store = MemoryLocalStore();
      const remoteId = 'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee';
      final remote = MemoryTransactionApi(
        tickets: [ticket().copyWith(id: remoteId)],
        dealers: const [DealerRef(id: 'dl-1', tenDaiLy: 'Đại lý test')],
        seasonIds: const ['mv-1'],
      );
      final repo = TransactionRepository(store: store, remote: remote);
      await repo.load();
      await repo.syncNow();
      expect(repo.getTickets(), hasLength(1));

      await repo.deleteTicket(remoteId);
      expect(repo.getTickets(), isEmpty);
      expect(remote.tickets, isEmpty);

      final reader = TransactionRepository(store: store, remote: remote);
      await reader.load();
      await reader.syncNow();
      expect(reader.getTickets(), isEmpty);
    });

    test('updateTicket overwrites the same id after reload', () async {
      final store = MemoryLocalStore();
      final writer = TransactionRepository(store: store);
      await writer.addTicket(ticket());
      await writer.updateTicket(
        ticket().copyWith(tenDaiLy: 'Đại lý đã sửa', donGiaGiaoDich: 40000),
      );

      final reader = TransactionRepository(store: store);
      await reader.load();
      expect(reader.getTickets(), hasLength(1));
      expect(reader.getTickets().first.tenDaiLy, 'Đại lý đã sửa');
      expect(reader.getTickets().first.donGiaGiaoDich, 40000);
    });

    test('remaining unsold kg subtracts closed settlements', () async {
      final repo = TransactionRepository(store: MemoryLocalStore());
      await repo.addTicket(ticket());
      expect(repo.remainingUnsoldKg(), 960);
      await repo.addSettlement(settlement());
      expect(repo.remainingUnsoldKg(), 460);
      expect(repo.totalClosedKg(), 500);
    });

    test('blocks closing more kg than a ticket still has', () async {
      final repo = TransactionRepository(store: MemoryLocalStore());
      await repo.addTicket(ticket());
      expect(repo.ticketRemainingKg(ticket()), 960);

      final over = repo.validateClosureSources([
        const ClosureSourceLine(
          loai: ClosureSourceLine.phieuCan,
          id: 'pc-test',
          ten: 'Đại lý test',
          kg: 2000,
        ),
      ]);
      expect(over, contains('quá tồn'));

      await repo.addSettlement(
        PriceSettlement(
          id: 'cg-src',
          daiLyId: 'dl-001',
          muaVuId: 'mv-001',
          tenDaiLy: 'Đại lý test',
          khoiLuongChotKg: 400,
          donGiaDaiLyChot: 38000,
          tongTienBan: 15200000,
          tienThucLinh: 15200000,
          ngayChot: DateTime(2025, 11, 2),
          nguonHang: const [
            ClosureSourceLine(
              loai: ClosureSourceLine.phieuCan,
              id: 'pc-test',
              ten: 'Đại lý test',
              kg: 400,
            ),
          ],
        ),
      );
      expect(repo.ticketRemainingKg(ticket()), 560);
    });

    test('deducts dealer warehouse and restores on delete', () async {
      final repo = TransactionRepository(store: MemoryLocalStore());
      repo.rememberWarehouseStock('dl-1', 1000);
      expect(repo.warehouseRemainingKg('dl-1'), 1000);
      await repo.addSettlement(
        PriceSettlement(
          id: 'cg-kho',
          daiLyId: 'dl-1',
          muaVuId: 'mv-1',
          tenDaiLy: 'Kho',
          khoiLuongChotKg: 200,
          donGiaDaiLyChot: 38000,
          tongTienBan: 7600000,
          tienThucLinh: 7600000,
          ngayChot: DateTime(2025, 11, 2),
          nguonHang: const [
            ClosureSourceLine(
              loai: ClosureSourceLine.khoDaiLy,
              id: 'dl-1',
              ten: 'Kho',
              kg: 200,
            ),
          ],
        ),
      );
      expect(repo.warehouseRemainingKg('dl-1'), 800);
      await repo.deleteSettlement('cg-kho');
      expect(repo.warehouseRemainingKg('dl-1'), 1000);
    });

    test('sums interest recorded on real price closures', () async {
      final repo = TransactionRepository(store: MemoryLocalStore());
      await repo.addSettlement(settlement());
      expect(repo.totalAccruedInterestOnClosures(), 0);
      await repo.addSettlement(
        PriceSettlement(
          id: 'cg-lai',
          daiLyId: 'dl-001',
          muaVuId: 'mv-001',
          tenDaiLy: 'Đại lý test',
          khoiLuongChotKg: 100,
          donGiaDaiLyChot: 38000,
          tongTienBan: 3800000,
          tienLaiPhatSinh: 250000,
          tienThucLinh: 3550000,
          ngayChot: DateTime(2025, 11, 2),
        ),
      );
      expect(repo.totalAccruedInterestOnClosures(), 250000);
    });

    SeasonSettlementSnapshot season() => SeasonSettlementSnapshot(
          id: 'qt-test',
          muaVuId: 'mv-001',
          tenVu: 'Vụ test',
          calculatedAt: DateTime(2025, 11, 1),
          report: const SeasonSettlementReport(
            totalProductionCost: 1000,
            totalAccruedLoanInterest: 0,
            totalAllInCost: 1000,
            totalGreenBeanKg: 10,
            breakEvenPricePerKg: 100,
            realizedRevenue: 2000,
            unsoldInventoryKg: 0,
            localReferencePricePerKg: 0,
            unsoldInventoryValuation: 0,
            totalSeasonValue: 2000,
            realizedNetProfit: 1000,
            estimatedTotalNetProfit: 1000,
            roiPercent: 100,
          ),
        );

    test('uploads local tickets that the server does not have', () async {
      final store = MemoryLocalStore();
      final remote = MemoryTransactionApi(
        dealers: const [DealerRef(id: 'dl-1', tenDaiLy: 'Đại lý test')],
        seasonIds: const ['mv-1'],
      );
      final repo = TransactionRepository(store: store, remote: remote);
      await repo.addTicket(ticket());

      expect(remote.tickets, hasLength(1));
      expect(repo.getTickets().first.id, 'remote-ticket-0');
      expect(remote.tickets.first.daiLyId, 'dl-1');
      expect(remote.tickets.first.muaVuId, 'mv-1');
    });

    test('uploads season settlements and pulls missing ones', () async {
      final store = MemoryLocalStore();
      final remote = MemoryTransactionApi(
        seasonIds: const ['aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee'],
        seasonSettlements: [
          season().copyWith(id: 'server-qt'),
        ],
      );
      final repo = TransactionRepository(store: store, remote: remote);
      await repo.load();
      await repo.syncNow();
      expect(repo.getSeasonSettlements().map((s) => s.id), contains('server-qt'));

      await repo.saveSeasonSettlement(season());
      expect(remote.seasonSettlements.map((s) => s.id), contains('remote-qt-0'));
    });
  });

  group('BAN_NGAY direct sale vs KY_GUI consignment with AppStore', () {
    test('BAN_NGAY increments AppStore revenue immediately while KY_GUI waits for settlement', () async {
      final repo = TransactionRepository(store: MemoryLocalStore());
      final store = AppStore.empty();
      store.attachTransactions(repo);
      store.addExpense(
        KhoanChi(
          id: 'kc-1',
          vuId: store.seasonId,
          khuVuon: store.garden,
          loai: 'Phân bón',
          giaiDoan: 'Bón phân lần 1',
          ngay: DateTime(2026, 5, 1),
          soLuong: 100,
          donGia: 150000,
        ),
      );
      store.hasPendingSync = false;

      var notifyCount = 0;
      store.addListener(() => notifyCount++);

      final directTicket = WeighingTicket(
        id: 'pc-direct-1',
        muaVuId: store.seasonId,
        daiLyId: 'dl-1',
        tenDaiLy: 'Đại lý An Bình',
        tongSoCanKg: 1020,
        doAmDoDuoc: 15,
        khoiLuongTinhKg: 1000,
        khoiLuongThucNhanKg: 1000,
        donGiaGiaoDich: 75000,
        thanhTien: 75000000,
        loaiXuLy: 'BAN_NGAY',
        ngayCan: DateTime(2026, 11, 20),
      );

      await repo.addTicket(directTicket);

      expect(notifyCount, 1);
      expect(store.hasPendingSync, isFalse);
      expect(repo.ticketRemainingKg(directTicket), 0);
      expect(repo.remainingUnsoldKg(), 0);
      expect(repo.totalDirectSaleRevenue(), 75000000);
      expect(store.revenue(), 75000000);
      expect(store.profit(), 75000000 - 15000000);
      expect(store.avgSellingPrice(), 75000);

      // Ký gửi ticket does not add revenue until settled via PriceSettlement.
      final consignTicket = WeighingTicket(
        id: 'pc-consign-1',
        muaVuId: store.seasonId,
        daiLyId: 'dl-1',
        tenDaiLy: 'Đại lý An Bình',
        tongSoCanKg: 510,
        doAmDoDuoc: 15,
        khoiLuongTinhKg: 500,
        khoiLuongThucNhanKg: 500,
        donGiaGiaoDich: 70000,
        thanhTien: 35000000,
        loaiXuLy: 'KY_GUI',
        ngayCan: DateTime(2026, 11, 21),
      );

      await repo.addTicket(consignTicket);
      expect(repo.ticketRemainingKg(consignTicket), 500);
      expect(repo.remainingUnsoldKg(), 500);
      expect(store.revenue(), 75000000);

      await repo.addSettlement(
        PriceSettlement(
          id: 'cg-1',
          daiLyId: 'dl-1',
          muaVuId: store.seasonId,
          tenDaiLy: 'Đại lý An Bình',
          khoiLuongChotKg: 500,
          donGiaDaiLyChot: 76000,
          tongTienBan: 38000000,
          tienThucLinh: 38000000,
          ngayChot: DateTime(2026, 11, 22),
          nguonPhieuCanIds: const ['pc-consign-1'],
          nguonHang: const [
            ClosureSourceLine(
              loai: ClosureSourceLine.phieuCan,
              id: 'pc-consign-1',
              ten: 'Đại lý An Bình',
              kg: 500,
            ),
          ],
        ),
      );

      expect(repo.ticketRemainingKg(consignTicket), 0);
      expect(repo.remainingUnsoldKg(), 0);
      expect(store.revenue(), 75000000 + 38000000);
    });

    test('syncs unified dealer warehouse stock when closing a KY_GUI ticket and restores on delete', () async {
      final repo = TransactionRepository(store: MemoryLocalStore());
      final consignTicket = WeighingTicket(
        id: 'pc-sync-1',
        muaVuId: 'mv-1',
        daiLyId: 'dl-sync',
        tenDaiLy: 'Đại lý Thống Nhất',
        tongSoCanKg: 1000,
        doAmDoDuoc: 15,
        khoiLuongTinhKg: 1000,
        khoiLuongThucNhanKg: 1000,
        loaiXuLy: 'KY_GUI',
        donGiaGiaoDich: 0,
        thanhTien: 0,
        ngayCan: DateTime(2026, 11, 20),
      );
      await repo.addTicket(consignTicket);
      // Backend already reflects that 1,000 kg inside tongTonKhoNguyenKg:
      repo.rememberWarehouseStock('dl-sync', 1000);

      await repo.addSettlement(
        PriceSettlement(
          id: 'cg-sync-1',
          daiLyId: 'dl-sync',
          muaVuId: 'mv-1',
          tenDaiLy: 'Đại lý Thống Nhất',
          khoiLuongChotKg: 600,
          donGiaDaiLyChot: 80000,
          tongTienBan: 48000000,
          tienThucLinh: 48000000,
          ngayChot: DateTime(2026, 11, 22),
          nguonPhieuCanIds: const ['pc-sync-1'],
          nguonHang: const [
            ClosureSourceLine(
              loai: ClosureSourceLine.phieuCan,
              id: 'pc-sync-1',
              ten: 'Đại lý Thống Nhất',
              kg: 600,
            ),
          ],
        ),
      );

      expect(repo.ticketRemainingKg(consignTicket), 400);
      expect(repo.warehouseRemainingKg('dl-sync'), 400);

      await repo.deleteSettlement('cg-sync-1');
      expect(repo.ticketRemainingKg(consignTicket), 1000);
      expect(repo.warehouseRemainingKg('dl-sync'), 1000);
    });
  });
}

