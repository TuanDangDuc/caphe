package com.caphe.dto;
import java.util.UUID;
import java.lang.Boolean;
import java.lang.String;
import java.math.BigDecimal;
import java.time.LocalDate;

public record KhoanUngTruocResponse(
    UUID id,
    String loaiUng,
    BigDecimal soTienGoc,
    BigDecimal laiSuatThoaThuan,
    LocalDate ngayUng,
    BigDecimal duNoConLai,
    Boolean daTatToan,
    UUID daiLyId
) {}
