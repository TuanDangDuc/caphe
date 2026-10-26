package com.caphe.dto;
import java.util.UUID;
import java.lang.String;
import java.math.BigDecimal;
import java.time.LocalDate;

public record NhatKyChiPhiResponse(
    UUID id,
    String giaiDoanSinhTruong,
    String hangMucChiPhi,
    BigDecimal soTien,
    LocalDate ngayGhiNhan,
    String ghiChu,
    UUID muaVuId
) {}
