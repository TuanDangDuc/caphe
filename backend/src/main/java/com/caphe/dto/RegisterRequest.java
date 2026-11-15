package com.caphe.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record RegisterRequest(
    @NotBlank(message = "Vui lòng nhập họ và tên") String hoTen,
    @NotBlank(message = "Vui lòng nhập số điện thoại hoặc email") String identifier,
    @NotBlank(message = "Vui lòng nhập mật khẩu")
    @Size(min = 6, message = "Mật khẩu phải từ 6 ký tự trở lên") String password,
    String khuVuc
) {}
