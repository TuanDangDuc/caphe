package com.caphe.dto;

import java.math.BigDecimal;
import jakarta.validation.constraints.NotNull;

public record BangBaremKettRequest(
    BigDecimal doAmNguyen,
    BigDecimal phanLeThapPhan,
    BigDecimal tyLeTruPhanTram
) {}
