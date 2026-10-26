package com.caphe.dto;
import java.util.UUID;
import java.lang.String;
import java.math.BigDecimal;

public record DaiLyKyGuiResponse(
    UUID id,
    String tenDaiLy,
    String soDienThoai,
    BigDecimal tongTonKhoNguyenKg,
    String trangThaiSo,
    UUID nongHoId
) {}
