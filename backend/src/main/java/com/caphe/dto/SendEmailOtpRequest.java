package com.caphe.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

public record SendEmailOtpRequest(
    @NotBlank @Email String email) {
}
