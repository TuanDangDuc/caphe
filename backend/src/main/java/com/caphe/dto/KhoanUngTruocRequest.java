package com.caphe.dto;
import java.util.UUID;
import java.lang.Boolean;
import java.lang.String;
import java.math.BigDecimal;
import java.time.LocalDate;
import jakarta.validation.constraints.NotNull;

public record KhoanUngTruocRequest(
    String loaiUng,
    BigDecimal soTienGoc,
    BigDecimal laiSuatThoaThuan,
    LocalDate ngayUng,
    BigDecimal duNoConLai,
    Boolean daTatToan,
    @NotNull
    UUID daiLyId
) {}
