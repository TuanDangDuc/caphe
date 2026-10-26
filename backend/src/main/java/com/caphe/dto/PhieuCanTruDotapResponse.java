package com.caphe.dto;
import java.util.UUID;
import java.lang.String;
import java.math.BigDecimal;

public record PhieuCanTruDotapResponse(
    UUID id,
    BigDecimal tongSoCanKg,
    BigDecimal coTruBi,
    BigDecimal soLuongBao,
    BigDecimal trongLuongVoBao,
    BigDecimal khoiLuongTinhKg,
    BigDecimal doAmDoDuoc,
    BigDecimal doTapDoDuoc,
    BigDecimal soKyTruChuanBao,
    BigDecimal coDuDiTruChuan,
    BigDecimal soKyTruThucTe,
    BigDecimal khoiLuongThucNhanKg,
    BigDecimal donGiaGiaoDich,
    BigDecimal thanhTien,
    String loaiXuLy,
    UUID muaVuId,
    UUID daiLyId
) {}
