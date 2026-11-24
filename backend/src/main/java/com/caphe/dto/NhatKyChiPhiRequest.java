package com.caphe.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;

public record NhatKyChiPhiRequest(
    @Size(max = 200)
    String giaiDoanSinhTruong,
    @Size(max = 200)
    String hangMucChiPhi,
    @PositiveOrZero
    BigDecimal soTien,
    LocalDate ngayGhiNhan,
    @Size(max = 2000)
    String ghiChu,
    @NotNull
    UUID muaVuId
) {}
