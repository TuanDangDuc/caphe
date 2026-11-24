package com.caphe.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.util.UUID;

public record DaiLyKyGuiRequest(
    @Size(max = 200)
    String tenDaiLy,
    @Size(max = 200)
    String soDienThoai,
    @PositiveOrZero
    BigDecimal tongTonKhoNguyenKg,
    @Size(max = 200)
    String trangThaiSo,
    @NotNull
    UUID nongHoId
) {}
