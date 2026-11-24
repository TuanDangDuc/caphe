package com.caphe.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.util.UUID;

public record MuaVuRequest(
    @Size(max = 200)
    String tenMuaVu,
    Integer namCanhTac,
    @PositiveOrZero
    BigDecimal tongCaTuoiKg,
    @PositiveOrZero
    BigDecimal tongCaNhanKg,
    @PositiveOrZero
    BigDecimal tyLeHaoHut,
    @PositiveOrZero
    BigDecimal giaVonHoaVon,
    BigDecimal loiNhuanRong,
    @Size(max = 200)
    String trangThai,
    @NotNull
    UUID nongHoId
) {}
