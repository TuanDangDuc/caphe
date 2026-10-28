package com.caphe.service;

import com.caphe.dto.AuthResponse;
import com.caphe.dto.OtpResponse;
import com.caphe.entity.NongHo;
import com.caphe.exception.AuthException;
import com.caphe.repository.NongHoRepository;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Duration;
import java.util.Optional;
import java.util.concurrent.TimeUnit;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class OtpAuthService {
    private static final String OTP_PREFIX = "nongho:auth:otp:";
    private static final String SEND_PREFIX = "nongho:auth:send:";
    private static final String ATTEMPT_PREFIX = "nongho:auth:attempt:";
    private final StringRedisTemplate redis;
    private final NongHoRepository nongHoRepository;
    private final JwtService jwtService;
    private final SmsGatewayService smsGatewayService;
    private final SecureRandom random = new SecureRandom();

    @Value("${auth.otp.ttl-seconds:300}") private long otpTtl;
    @Value("${auth.otp.send-cooldown-seconds:60}") private long sendCooldown;
    @Value("${auth.otp.max-sends-per-hour:5}") private long maxSends;
    @Value("${auth.otp.max-verification-attempts:5}") private long maxAttempts;

    public OtpResponse sendOtp(String rawPhone) {
        String phone = normalize(rawPhone);
        String cooldownKey = SEND_PREFIX + phone + ":cooldown";
        if (Boolean.TRUE.equals(redis.hasKey(cooldownKey))) {
            throw new AuthException(HttpStatus.TOO_MANY_REQUESTS, "Vui lòng đợi trước khi yêu cầu OTP mới");
        }
        String countKey = SEND_PREFIX + phone + ":hour";
        Long count = redis.opsForValue().increment(countKey);
        if (count != null && count == 1) redis.expire(countKey, 1, TimeUnit.HOURS);
        if (count != null && count > maxSends) {
            throw new AuthException(HttpStatus.TOO_MANY_REQUESTS, "Đã vượt quá số lần gửi OTP trong giờ");
        }
        String otp = "%06d".formatted(random.nextInt(1_000_000));
        redis.opsForValue().set(OTP_PREFIX + phone, hash(otp), Duration.ofSeconds(otpTtl));
        redis.opsForValue().set(cooldownKey, "1", Duration.ofSeconds(sendCooldown));
        redis.delete(ATTEMPT_PREFIX + phone);
        try {
            smsGatewayService.sendOtp(phone, otp);
        } catch (RuntimeException exception) {
            redis.delete(OTP_PREFIX + phone);
            throw new AuthException(HttpStatus.SERVICE_UNAVAILABLE, exception.getMessage());
        }
        return new OtpResponse("OTP đã được gửi", otpTtl);
    }

    public AuthResponse verifyOtp(String rawPhone, String otp) {
        String phone = normalize(rawPhone);
        String attemptsKey = ATTEMPT_PREFIX + phone;
        Long attempts = redis.opsForValue().increment(attemptsKey);
        if (attempts != null && attempts == 1) redis.expire(attemptsKey, otpTtl, TimeUnit.SECONDS);
        if (attempts != null && attempts > maxAttempts) {
            throw new AuthException(HttpStatus.TOO_MANY_REQUESTS, "Đã vượt quá số lần xác nhận OTP");
        }
        String expected = redis.opsForValue().get(OTP_PREFIX + phone);
        if (expected == null || !MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8), hash(otp).getBytes(StandardCharsets.UTF_8))) {
            throw new AuthException(HttpStatus.UNAUTHORIZED, "OTP không hợp lệ hoặc đã hết hạn");
        }
        redis.delete(OTP_PREFIX + phone);
        redis.delete(attemptsKey);
        NongHo nongHo = nongHoRepository.findBySoDienThoai(phone)
            .orElseGet(() -> nongHoRepository.save(NongHo.builder().soDienThoai(phone).build()));
        return new AuthResponse(jwtService.generateToken(nongHo), "Bearer", jwtService.getExpirationSeconds(), nongHo.getId());
    }

    public static String normalize(String value) {
        String phone = value.replaceAll("[^0-9+]", "");
        if (phone.startsWith("0")) phone = "+84" + phone.substring(1);
        if (!phone.matches("^\\+[1-9][0-9]{7,14}$")) throw new AuthException(HttpStatus.BAD_REQUEST, "Số điện thoại không hợp lệ");
        return phone;
    }

    private String hash(String otp) {
        try {
            return java.util.HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(otp.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception exception) {
            throw new IllegalStateException(exception);
        }
    }
}
