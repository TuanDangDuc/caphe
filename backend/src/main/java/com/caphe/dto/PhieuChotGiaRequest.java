package com.caphe.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;

public record PhieuChotGiaRequest(
    @PositiveOrZero
    BigDecimal khoiLuongChotKg,
    @PositiveOrZero
    BigDecimal donGiaDaiLyChot,
    @PositiveOrZero
    BigDecimal tongTienBan,
    @PositiveOrZero
    BigDecimal tienGocCanTru,
    @PositiveOrZero
    BigDecimal tienLaiPhatSinh,
    @PositiveOrZero
    BigDecimal tienThucLinh,
    LocalDate ngayChot,
    @NotNull
    UUID daiLyId,
    @NotNull
    UUID muaVuId
) {}
