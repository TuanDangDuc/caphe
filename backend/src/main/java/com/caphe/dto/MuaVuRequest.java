package com.caphe.dto;
import java.util.UUID;
import java.lang.Integer;
import java.lang.String;
import java.math.BigDecimal;
import jakarta.validation.constraints.NotNull;

public record MuaVuRequest(
    String tenMuaVu,
    Integer namCanhTac,
    BigDecimal tongCaTuoiKg,
    BigDecimal tongCaNhanKg,
    BigDecimal tyLeHaoHut,
    BigDecimal giaVonHoaVon,
    BigDecimal loiNhuanRong,
    String trangThai,
    @NotNull
    UUID nongHoId
) {}
