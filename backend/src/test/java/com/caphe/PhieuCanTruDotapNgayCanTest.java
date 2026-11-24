package com.caphe;

import com.caphe.config.NongHoUserDetails;
import com.caphe.dto.PhieuCanTruDotapRequest;
import com.caphe.dto.PhieuCanTruDotapResponse;
import com.caphe.entity.MuaVu;
import com.caphe.entity.NongHo;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.NongHoRepository;
import com.caphe.service.PhieuCanTruDotapService;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.transaction.annotation.Transactional;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@Transactional
class PhieuCanTruDotapNgayCanTest {

    @Autowired
    private PhieuCanTruDotapService service;

    @Autowired
    private NongHoRepository nongHoRepository;

    @Autowired
    private MuaVuRepository muaVuRepository;

    @Autowired
    private DaiLyKyGuiRepository daiLyKyGuiRepository;

    private MuaVu muaVu;
    private SoDaiLyKyGui daiLy;

    @BeforeEach
    void setUp() {
        NongHo farmer = nongHoRepository.save(NongHo.builder()
                .hoTen("Nông Hộ Test Ngày Cân")
                .soDienThoai("+84909887766")
                .khuVuc("Đắk Lắk")
                .build());

        NongHoUserDetails userDetails = new NongHoUserDetails(
                farmer.getId(),
                farmer.getSoDienThoai(),
                List.of());
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken(userDetails, null, userDetails.getAuthorities()));

        muaVu = muaVuRepository.save(MuaVu.builder()
                .nongHo(farmer)
                .tenMuaVu("Vụ 2026–2027")
                .namCanhTac(2026)
                .trangThai("Đang thu hoạch")
                .build());

        daiLy = daiLyKyGuiRepository.save(SoDaiLyKyGui.builder()
                .nongHo(farmer)
                .tenDaiLy("Đại lý Test Ngày Cân")
                .soDienThoai("0909887766")
                .tongTonKhoNguyenKg(BigDecimal.ZERO)
                .trangThaiSo("Đang hoạt động")
                .build());
    }

    @AfterEach
    void tearDown() {
        SecurityContextHolder.clearContext();
    }

    @Test
    void testCreateWithExplicitNgayCan() {
        LocalDate testDate = LocalDate.of(2026, 11, 14);

        PhieuCanTruDotapRequest request = new PhieuCanTruDotapRequest(
                BigDecimal.valueOf(1000),
                BigDecimal.ZERO,
                BigDecimal.valueOf(10),
                BigDecimal.valueOf(0.5),
                BigDecimal.valueOf(995),
                BigDecimal.valueOf(15.0),
                BigDecimal.valueOf(0.1),
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                BigDecimal.valueOf(995),
                BigDecimal.valueOf(50000),
                BigDecimal.valueOf(49750000),
                "Cà nhân",
                testDate,
                muaVu.getId(),
                daiLy.getId()
        );

        PhieuCanTruDotapResponse response = service.create(request);
        assertNotNull(response.id());
        assertEquals(testDate, response.ngayCan());

        PhieuCanTruDotapResponse fetched = service.getById(response.id());
        assertEquals(testDate, fetched.ngayCan());
    }

    @Test
    void testCreateWithNullNgayCanDefaultsToNow() {
        PhieuCanTruDotapRequest request = new PhieuCanTruDotapRequest(
                BigDecimal.valueOf(1000),
                BigDecimal.ZERO,
                BigDecimal.valueOf(10),
                BigDecimal.valueOf(0.5),
                BigDecimal.valueOf(995),
                BigDecimal.valueOf(15.0),
                BigDecimal.valueOf(0.1),
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                BigDecimal.ZERO,
                BigDecimal.valueOf(995),
                BigDecimal.valueOf(50000),
                BigDecimal.valueOf(49750000),
                "Cà nhân",
                null,
                muaVu.getId(),
                daiLy.getId()
        );

        PhieuCanTruDotapResponse response = service.create(request);
        assertNotNull(response.id());
        assertEquals(LocalDate.now(), response.ngayCan());
    }
}
