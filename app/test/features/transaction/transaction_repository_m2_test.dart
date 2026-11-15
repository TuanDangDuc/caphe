import 'package:caphe_app/features/transaction/data/transaction_api.dart';
import 'package:caphe_app/features/transaction/data/transaction_repository.dart';
import 'package:caphe_app/features/transaction/models/price_settlement.dart';
import 'package:caphe_app/features/transaction/models/season_settlement_snapshot.dart';
import 'package:caphe_app/features/transaction/models/weighing_ticket.dart';
import 'package:caphe_app/services/local_storage_store.dart';
import 'package:flutter_test/flutter_test.dart';

class MockTransactionRemoteApi implements TransactionRemoteApi {
  WeighingTicket? lastUpdatedTicket;
  final List<DealerRef> dealers = [
    const DealerRef(
      id: '22222222-2222-2222-2222-222222222222',
      tenDaiLy: 'Đại lý An Phát',
    ),
  ];
  final List<String> seasons = ['33333333-3333-3333-3333-333333333333'];

  @override
  Future<List<DealerRef>> fetchDealers() async => dealers;

  @override
  Future<List<String>> fetchSeasonIds() async => seasons;

  @override
  Future<WeighingTicket> updateTicket(WeighingTicket ticket) async {
    lastUpdatedTicket = ticket;
    return ticket;
  }

  @override
  Future<WeighingTicket> createTicket(WeighingTicket ticket) async => ticket;

  @override
  Future<List<WeighingTicket>> fetchTickets(
    Map<String, String> dealerNames,
  ) async => [];

  @override
  Future<List<PriceSettlement>> fetchSettlements(
    Map<String, String> dealerNames,
  ) async => [];

  @override
  Future<List<SeasonSettlementSnapshot>> fetchSeasonSettlements() async => [];

  @override
  Future<PriceSettlement> createSettlement(
    PriceSettlement settlement,
  ) async => settlement;

  @override
  Future<SeasonSettlementSnapshot> createSeasonSettlement(
    SeasonSettlementSnapshot snapshot,
  ) async => snapshot;

  @override
  Future<void> deleteTicket(String id) async {}

  @override
  Future<void> deleteSettlement(String id) async {}

  @override
  Future<void> deleteSeasonSettlement(String id) async {}
}

void main() {
  test('updateTicket passes ticket through _withServerLinks before calling remote.updateTicket', () async {
    final mockRemote = MockTransactionRemoteApi();
    final repo = TransactionRepository(
      store: MemoryLocalStore(),
      remote: mockRemote,
    );

    // Create a ticket with a server UUID but without linked daiLyId / muaVuId
    final ticket = WeighingTicket(
      id: '11111111-1111-1111-1111-111111111111',
      ngayCan: DateTime.now(),
      tenDaiLy: 'Đại lý An Phát',
      tongSoCanKg: 1000,
      coTruBi: true,
      soLuongBao: 10,
      trongLuongVoBao: 0.5,
      khoiLuongTinhKg: 995,
      doAmDoDuoc: 15,
      doTapDoDuoc: 1,
      coDuDiTruChuan: false,
      soKyTruThucTe: 0,
      khoiLuongThucNhanKg: 995,
      donGiaGiaoDich: 100000,
      thanhTien: 99500000,
      loaiXuLy: 'Cà xô',
      daiLyId: '', // Unlinked
      muaVuId: '', // Unlinked
    );

    await repo.updateTicket(ticket);

    // Verify remote received the ticket linked with dealer and season UUIDs
    expect(mockRemote.lastUpdatedTicket, isNotNull);
    expect(
      mockRemote.lastUpdatedTicket!.daiLyId,
      equals('22222222-2222-2222-2222-222222222222'),
    );
    expect(
      mockRemote.lastUpdatedTicket!.muaVuId,
      equals('33333333-3333-3333-3333-333333333333'),
    );
    expect(mockRemote.lastUpdatedTicket!.id, equals('11111111-1111-1111-1111-111111111111'));
    expect(mockRemote.lastUpdatedTicket!.tenDaiLy, equals('Đại lý An Phát'));
  });
}
