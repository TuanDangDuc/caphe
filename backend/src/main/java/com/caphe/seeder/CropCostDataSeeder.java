package com.caphe.seeder;

import com.caphe.entity.MuaVu;
import com.caphe.entity.NhatKyChiPhi;
import com.caphe.entity.NongHo;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.NhatKyChiPhiRepository;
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
@Order(1)
@RequiredArgsConstructor
@Slf4j
public class CropCostDataSeeder implements CommandLineRunner {

    private final NongHoRepository nongHoRepository;
    private final MuaVuRepository muaVuRepository;
    private final NhatKyChiPhiRepository nhatKyChiPhiRepository;

    @Override
    public void run(String... args) {
        if (nongHoRepository.count() == 0) {
            NongHo defaultFarmer = NongHo.builder()
                    .hoTen("Nông hộ Nguyễn Văn Minh")
                    .soDienThoai("0903123456")
                    .khuVuc("Đắk Lắk")
                    .build();
            nongHoRepository.save(defaultFarmer);
            log.info("Seeded default farmer: {}", defaultFarmer.getHoTen());
        }

        NongHo farmer = nongHoRepository.findAll().get(0);

        if (muaVuRepository.count() == 0) {
            MuaVu mv1 = MuaVu.builder()
                    .nongHo(farmer)
                    .tenMuaVu("Mùa vụ 2025–2026")
                    .namCanhTac(2025)
                    .tongCaTuoiKg(BigDecimal.valueOf(12480))
                    .tongCaNhanKg(BigDecimal.valueOf(2780))
                    .tyLeHaoHut(BigDecimal.valueOf(4.49))
                    .giaVonHoaVon(BigDecimal.valueOf(45000))
                    .loiNhuanRong(BigDecimal.valueOf(15000000))
                    .trangThai("Đang thu hoạch")
                    .build();

            MuaVu mv2 = MuaVu.builder()
                    .nongHo(farmer)
                    .tenMuaVu("Mùa vụ 2024–2025")
                    .namCanhTac(2024)
                    .tongCaTuoiKg(BigDecimal.valueOf(9760))
                    .tongCaNhanKg(BigDecimal.valueOf(2180))
                    .tyLeHaoHut(BigDecimal.valueOf(4.48))
                    .giaVonHoaVon(BigDecimal.valueOf(42000))
                    .loiNhuanRong(BigDecimal.valueOf(10500000))
                    .trangThai("Đã kết thúc")
                    .build();

            muaVuRepository.save(mv1);
            muaVuRepository.save(mv2);

            nhatKyChiPhiRepository.save(NhatKyChiPhi.builder()
                    .muaVu(mv1)
                    .giaiDoanSinhTruong("Nuôi trái")
                    .hangMucChiPhi("Phân bón")
                    .soTien(BigDecimal.valueOf(8500000))
                    .ngayGhiNhan(LocalDate.of(2025, 10, 18))
                    .ghiChu("Phân bón đợt 2 – NPK + vi lượng")
                    .build());

            nhatKyChiPhiRepository.save(NhatKyChiPhi.builder()
                    .muaVu(mv1)
                    .giaiDoanSinhTruong("Nuôi trái")
                    .hangMucChiPhi("Nhân công")
                    .soTien(BigDecimal.valueOf(3200000))
                    .ngayGhiNhan(LocalDate.of(2025, 10, 12))
                    .ghiChu("Tỉa cành, vệ sinh vườn")
                    .build());

            nhatKyChiPhiRepository.save(NhatKyChiPhi.builder()
                    .muaVu(mv1)
                    .giaiDoanSinhTruong("Thu hoạch")
                    .hangMucChiPhi("Thuốc BVTV")
                    .soTien(BigDecimal.valueOf(1750000))
                    .ngayGhiNhan(LocalDate.of(2025, 10, 6))
                    .ghiChu("Phun phòng nấm cuống quả")
                    .build());

            log.info("Seeded CropCost data successfully.");
        }
    }
}

