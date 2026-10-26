package com.caphe.dto;
import java.util.UUID;
import java.math.BigDecimal;
import java.time.LocalDate;
import jakarta.validation.constraints.NotNull;

public record PhieuChotGiaRequest(
    BigDecimal khoiLuongChotKg,
    BigDecimal donGiaDaiLyChot,
    BigDecimal tongTienBan,
    BigDecimal tienGocCanTru,
    BigDecimal tienLaiPhatSinh,
    BigDecimal tienThucLinh,
    LocalDate ngayChot,
    @NotNull
    UUID daiLyId,
    @NotNull
    UUID muaVuId
) {}
