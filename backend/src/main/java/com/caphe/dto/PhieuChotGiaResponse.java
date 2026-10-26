package com.caphe.dto;
import java.util.UUID;
import java.math.BigDecimal;
import java.time.LocalDate;

public record PhieuChotGiaResponse(
    UUID id,
    BigDecimal khoiLuongChotKg,
    BigDecimal donGiaDaiLyChot,
    BigDecimal tongTienBan,
    BigDecimal tienGocCanTru,
    BigDecimal tienLaiPhatSinh,
    BigDecimal tienThucLinh,
    LocalDate ngayChot,
    UUID daiLyId,
    UUID muaVuId
) {}
