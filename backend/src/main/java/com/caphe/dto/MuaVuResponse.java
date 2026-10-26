package com.caphe.dto;
import java.util.UUID;
import java.lang.Integer;
import java.lang.String;
import java.math.BigDecimal;

public record MuaVuResponse(
    UUID id,
    String tenMuaVu,
    Integer namCanhTac,
    BigDecimal tongCaTuoiKg,
    BigDecimal tongCaNhanKg,
    BigDecimal tyLeHaoHut,
    BigDecimal giaVonHoaVon,
    BigDecimal loiNhuanRong,
    String trangThai,
    UUID nongHoId
) {}
