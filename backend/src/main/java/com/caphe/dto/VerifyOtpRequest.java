package com.caphe.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

public record VerifyOtpRequest(
    @NotBlank @Pattern(regexp = "^[0-9+() .-]{8,20}$") String soDienThoai,
    @NotBlank @Pattern(regexp = "^[0-9]{6}$") String otp) {
}
