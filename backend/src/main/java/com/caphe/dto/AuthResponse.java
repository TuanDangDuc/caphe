package com.caphe.dto;

import java.util.UUID;

public record AuthResponse(String accessToken, String tokenType, long expiresInSeconds, UUID nongHoId) {
}
