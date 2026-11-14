package com.caphe.service;

import com.caphe.entity.NongHo;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.Date;
import java.util.UUID;
import java.util.function.Function;
import javax.crypto.SecretKey;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class JwtService {
    private final SecretKey key;
    private final long expirationMs;

    public JwtService(@Value("${jwt.secret:}") String configuredSecret,
                      @Value("${jwt.expiration-ms:3600000}") long expirationMs) {
        this.key = configuredSecret == null || configuredSecret.isBlank()
            ? Keys.secretKeyFor(io.jsonwebtoken.SignatureAlgorithm.HS256)
            : Keys.hmacShaKeyFor(Base64.getDecoder().decode(configuredSecret));
        this.expirationMs = expirationMs;
    }

    public String generateToken(NongHo nongHo) {
        Date now = new Date();
        String subject = nongHo.getSoDienThoai() != null ? nongHo.getSoDienThoai() : nongHo.getEmail();
        return Jwts.builder().subject(subject)
            .claim("nongHoId", nongHo.getId().toString())
            .issuedAt(now).expiration(new Date(now.getTime() + expirationMs))
            .signWith(key).compact();
    }

    public String extractUsername(String token) {
        return extractClaim(token, Claims::getSubject);
    }

    public UUID extractNongHoId(String token) {
        String idStr = extractClaim(token, claims -> claims.get("nongHoId", String.class));
        return idStr != null ? UUID.fromString(idStr) : null;
    }

    public boolean isValid(String token, String phoneNumber) {
        try {
            return phoneNumber.equals(extractUsername(token)) && !extractClaim(token, Claims::getExpiration).before(new Date());
        } catch (RuntimeException exception) {
            return false;
        }
    }

    private <T> T extractClaim(String token, Function<Claims, T> resolver) {
        return resolver.apply(Jwts.parser().verifyWith(key).build().parseSignedClaims(token).getPayload());
    }

    public long getExpirationSeconds() {
        return expirationMs / 1000;
    }
}
