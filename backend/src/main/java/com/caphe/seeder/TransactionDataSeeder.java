package com.caphe.seeder;

import com.caphe.entity.BangBaremKett;
import com.caphe.entity.MuaVu;
import com.caphe.entity.PhieuCanTruDotap;
import com.caphe.entity.PhieuChotGia;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.repository.BangBaremKettRepository;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.PhieuCanTruDotapRepository;
import com.caphe.repository.PhieuChotGiaRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.time.LocalDate;

@Component
@Profile("dev")
@Order(3)
@RequiredArgsConstructor
@Slf4j
public class TransactionDataSeeder implements CommandLineRunner {

    private final BangBaremKettRepository baremRepository;
    private final PhieuCanTruDotapRepository canTruRepository;
    private final PhieuChotGiaRepository chotGiaRepository;
    private final MuaVuRepository muaVuRepository;
    private final DaiLyKyGuiRepository daiLyKyGuiRepository;

    @Override
    public void run(String... args) {
        if (baremRepository.count() == 0) {
            // Seed sample standard Kett II barem points
            for (int intPart = 15; intPart <= 22; intPart++) {
                for (int frac = 0; frac <= 9; frac++) {
                    double moisture = intPart + frac * 0.1;
                    double deduction = (moisture - 15.0) * 1.2; // standard curve
                    baremRepository.save(BangBaremKett.builder()
                            .doAmNguyen(BigDecimal.valueOf(intPart))
                            .phanLeThapPhan(BigDecimal.valueOf(frac))
                            .tyLeTruPhanTram(BigDecimal.valueOf(Math.max(0.0, deduction)))
                            .build());
                }
            }
            log.info("Seeded BangBaremKett table data.");
        }

        if (canTruRepository.count() == 0 && muaVuRepository.count() > 0 && daiLyKyGuiRepository.count() > 0) {
            MuaVu mv = muaVuRepository.findAll().get(0);
            SoDaiLyKyGui dl = daiLyKyGuiRepository.findAll().get(0);

            canTruRepository.save(PhieuCanTruDotap.builder()
                    .muaVu(mv)
                    .daiLy(dl)
                    .tongSoCanKg(BigDecimal.valueOf(1300))
                    .coTruBi(BigDecimal.valueOf(1))
                    .soLuongBao(BigDecimal.valueOf(12))
                    .trongLuongVoBao(BigDecimal.valueOf(0.5))
                    .khoiLuongTinhKg(BigDecimal.valueOf(1294))
                    .doAmDoDuoc(BigDecimal.valueOf(18.0))
                    .doTapDoDuoc(BigDecimal.valueOf(0.5))
                    .soKyTruThucTe(BigDecimal.valueOf(54))
                    .khoiLuongThucNhanKg(BigDecimal.valueOf(1240))
                    .donGiaGiaoDich(BigDecimal.valueOf(38000))
                    .thanhTien(BigDecimal.valueOf(47120000))
                    .loaiXuLy("Cà nhân")
                    .ngayCan(LocalDate.of(2025, 10, 20))
                    .build());

            chotGiaRepository.save(PhieuChotGia.builder()
                    .muaVu(mv)
                    .daiLy(dl)
                    .khoiLuongChotKg(BigDecimal.valueOf(1100))
                    .donGiaDaiLyChot(BigDecimal.valueOf(38500))
                    .tongTienBan(BigDecimal.valueOf(42350000))
                    .tienGocCanTru(BigDecimal.valueOf(12000000))
                    .tienLaiPhatSinh(BigDecimal.valueOf(288000))
                    .tienThucLinh(BigDecimal.valueOf(30062000))
                    .ngayChot(LocalDate.of(2025, 10, 31))
                    .build());

            log.info("Seeded Transaction data successfully.");
        }
    }
}

