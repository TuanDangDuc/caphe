package com.caphe.dto;

import java.util.UUID;

public record AuthResponse(
        String accessToken,
        String tokenType,
        long expiresInSeconds,
        UUID nongHoId,
        String hoTen,
        String soDienThoai,
        String email,
        String khuVuc) {
    public AuthResponse(String accessToken, String tokenType, long expiresInSeconds, UUID nongHoId) {
        this(accessToken, tokenType, expiresInSeconds, nongHoId, null, null, null, null);
    }
}
