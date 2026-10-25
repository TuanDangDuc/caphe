package com.caphe.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

public record PhieuChotGiaResponse(
    Long id,
    BigDecimal khoiLuongChotKg,
    BigDecimal donGiaDaiLyChot,
    BigDecimal tongTienBan,
    BigDecimal tienGocCanTru,
    BigDecimal tienLaiPhatSinh,
    BigDecimal tienThucLinh,
    LocalDate ngayChot,
    Long daiLyId,
    Long muaVuId
) {}
