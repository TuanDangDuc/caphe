package com.caphe.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;

public record PhieuCanTruDotapRequest(
    @PositiveOrZero
    BigDecimal tongSoCanKg,
    @PositiveOrZero
    BigDecimal coTruBi,
    @PositiveOrZero
    BigDecimal soLuongBao,
    @PositiveOrZero
    BigDecimal trongLuongVoBao,
    @PositiveOrZero
    BigDecimal khoiLuongTinhKg,
    @PositiveOrZero
    BigDecimal doAmDoDuoc,
    @PositiveOrZero
    BigDecimal doTapDoDuoc,
    @PositiveOrZero
    BigDecimal soKyTruChuanBao,
    @PositiveOrZero
    BigDecimal coDuDiTruChuan,
    @PositiveOrZero
    BigDecimal soKyTruThucTe,
    @PositiveOrZero
    BigDecimal khoiLuongThucNhanKg,
    @PositiveOrZero
    BigDecimal donGiaGiaoDich,
    @PositiveOrZero
    BigDecimal thanhTien,
    @Size(max = 200)
    String loaiXuLy,
    LocalDate ngayCan,
    @NotNull
    UUID muaVuId,
    @NotNull
    UUID daiLyId
) {}
