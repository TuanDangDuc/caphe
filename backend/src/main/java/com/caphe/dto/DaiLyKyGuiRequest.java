package com.caphe.dto;
import java.util.UUID;
import java.lang.String;
import java.math.BigDecimal;
import jakarta.validation.constraints.NotNull;

public record DaiLyKyGuiRequest(
    String tenDaiLy,
    String soDienThoai,
    BigDecimal tongTonKhoNguyenKg,
    String trangThaiSo,
    @NotNull
    UUID nongHoId
) {}
