package com.caphe.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;

public record KhoanUngTruocRequest(
    @Size(max = 200)
    String loaiUng,
    @PositiveOrZero
    BigDecimal soTienGoc,
    @PositiveOrZero
    BigDecimal laiSuatThoaThuan,
    LocalDate ngayUng,
    @PositiveOrZero
    BigDecimal duNoConLai,
    Boolean daTatToan,
    @NotNull
    UUID daiLyId
) {}
