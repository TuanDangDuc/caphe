package com.caphe.dto;

import java.lang.String;
import java.math.BigDecimal;
import java.time.LocalDate;

public record NhatKyChiPhiResponse(
    Long id,
    String giaiDoanSinhTruong,
    String hangMucChiPhi,
    BigDecimal soTien,
    LocalDate ngayGhiNhan,
    String ghiChu,
    Long muaVuId
) {}
