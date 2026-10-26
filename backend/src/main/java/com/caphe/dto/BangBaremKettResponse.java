package com.caphe.dto;
import java.util.UUID;
import java.math.BigDecimal;

public record BangBaremKettResponse(
    UUID id,
    BigDecimal doAmNguyen,
    BigDecimal phanLeThapPhan,
    BigDecimal tyLeTruPhanTram
) {}
