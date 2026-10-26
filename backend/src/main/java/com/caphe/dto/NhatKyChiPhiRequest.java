package com.caphe.dto;
import java.util.UUID;
import java.lang.String;
import java.math.BigDecimal;
import java.time.LocalDate;
import jakarta.validation.constraints.NotNull;

public record NhatKyChiPhiRequest(
    String giaiDoanSinhTruong,
    String hangMucChiPhi,
    BigDecimal soTien,
    LocalDate ngayGhiNhan,
    String ghiChu,
    @NotNull
    UUID muaVuId
) {}
