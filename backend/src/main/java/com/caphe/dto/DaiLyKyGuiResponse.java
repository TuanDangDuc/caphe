package com.caphe.dto;

import java.lang.String;
import java.math.BigDecimal;

public record DaiLyKyGuiResponse(
    Long id,
    String tenDaiLy,
    String soDienThoai,
    BigDecimal tongTonKhoNguyenKg,
    String trangThaiSo,
    Long nongHoId
) {}
