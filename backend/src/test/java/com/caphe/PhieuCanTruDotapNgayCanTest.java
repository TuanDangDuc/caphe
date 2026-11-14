package com.caphe;

import com.caphe.dto.PhieuCanTruDotapRequest;
import com.caphe.dto.PhieuCanTruDotapResponse;
import com.caphe.entity.MuaVu;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.MuaVuRepository;
import com.caphe.service.PhieuCanTruDotapService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@Transactional
class PhieuCanTruDotapNgayCanTest {

    @Autowired
    private PhieuCanTruDotapService service;

    @Autowired
    private MuaVuRepository muaVuRepository;

    @Autowired
    private DaiLyKyGuiRepository daiLyKyGuiRepository;

    @Test
    void testCreateWithExplicitNgayCan() {
        MuaVu muaVu = muaVuRepository.findAll().get(0);
        SoDaiLyKyGui daiLy = daiLyKyGuiRepository.findAll().get(0);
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
        MuaVu muaVu = muaVuRepository.findAll().get(0);
        SoDaiLyKyGui daiLy = daiLyKyGuiRepository.findAll().get(0);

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
