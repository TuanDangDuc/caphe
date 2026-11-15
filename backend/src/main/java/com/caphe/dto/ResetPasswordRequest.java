package com.caphe.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ResetPasswordRequest(
    @NotBlank(message = "Vui lòng nhập số điện thoại hoặc email") String identifier,
    @NotBlank(message = "Vui lòng nhập mã OTP") String otp,
    @NotBlank(message = "Vui lòng nhập mật khẩu mới")
    @Size(min = 6, message = "Mật khẩu phải từ 6 ký tự trở lên") String newPassword
) {}
