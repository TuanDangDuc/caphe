package com.caphe.seeder;

import com.caphe.entity.KhoanUngTruoc;
import com.caphe.entity.NongHo;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.KhoanUngTruocRepository;
import com.caphe.repository.NongHoRepository;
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
@Order(2)
@RequiredArgsConstructor
@Slf4j
public class PartnerAdvanceDataSeeder implements CommandLineRunner {

    private final NongHoRepository nongHoRepository;
    private final DaiLyKyGuiRepository daiLyKyGuiRepository;
    private final KhoanUngTruocRepository khoanUngTruocRepository;

    @Override
    public void run(String... args) {
        if (nongHoRepository.count() == 0) return;
        NongHo farmer = nongHoRepository.findAll().get(0);

        if (daiLyKyGuiRepository.count() == 0) {
            SoDaiLyKyGui dl1 = SoDaiLyKyGui.builder()
                    .nongHo(farmer)
                    .tenDaiLy("Đại lý Minh Phát")
                    .soDienThoai("0903 456 789")
                    .tongTonKhoNguyenKg(BigDecimal.valueOf(3250))
                    .trangThaiSo("Đang hoạt động")
                    .build();

            SoDaiLyKyGui dl2 = SoDaiLyKyGui.builder()
                    .nongHo(farmer)
                    .tenDaiLy("Đại lý Cường Thịnh")
                    .soDienThoai("0912 345 678")
                    .tongTonKhoNguyenKg(BigDecimal.valueOf(1820))
                    .trangThaiSo("Đang hoạt động")
                    .build();

            daiLyKyGuiRepository.save(dl1);
            daiLyKyGuiRepository.save(dl2);

            khoanUngTruocRepository.save(KhoanUngTruoc.builder()
                    .daiLy(dl1)
                    .loaiUng("Tiền mặt")
                    .soTienGoc(BigDecimal.valueOf(12000000))
                    .laiSuatThoaThuan(BigDecimal.valueOf(1.2))
                    .ngayUng(LocalDate.of(2025, 9, 5))
                    .duNoConLai(BigDecimal.valueOf(12000000))
                    .daTatToan(false)
                    .build());

            khoanUngTruocRepository.save(KhoanUngTruoc.builder()
                    .daiLy(dl2)
                    .loaiUng("Vật tư – Phân bón")
                    .soTienGoc(BigDecimal.valueOf(6500000))
                    .laiSuatThoaThuan(BigDecimal.valueOf(1.0))
                    .ngayUng(LocalDate.of(2025, 8, 22))
                    .duNoConLai(BigDecimal.valueOf(6500000))
                    .daTatToan(false)
                    .build());

            log.info("Seeded PartnerAdvance data successfully.");
        }
    }
}

