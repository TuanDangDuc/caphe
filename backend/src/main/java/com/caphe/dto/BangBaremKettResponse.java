package com.caphe.dto;

import java.math.BigDecimal;

public record BangBaremKettResponse(
    Long id,
    BigDecimal doAmNguyen,
    BigDecimal phanLeThapPhan,
    BigDecimal tyLeTruPhanTram
) {}
