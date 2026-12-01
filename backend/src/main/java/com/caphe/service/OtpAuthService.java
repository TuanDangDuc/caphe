package com.caphe.service;

import com.caphe.dto.AuthResponse;
import com.caphe.dto.LoginRequest;
import com.caphe.dto.OtpResponse;
import com.caphe.dto.RegisterRequest;
import com.caphe.dto.ResetPasswordRequest;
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
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class OtpAuthService {
    private static final String OTP_PREFIX = "nongho:auth:otp:";
    private static final String SEND_PREFIX = "nongho:auth:send:";
    private static final String ATTEMPT_PREFIX = "nongho:auth:attempt:";
    private static final String EMAIL_OTP_PREFIX = "nongho:auth:email-otp:";
    private static final String EMAIL_SEND_PREFIX = "nongho:auth:email-send:";
    private static final String EMAIL_ATTEMPT_PREFIX = "nongho:auth:email-attempt:";
    private final StringRedisTemplate redis;
    private final NongHoRepository nongHoRepository;
    private final JwtService jwtService;
    private final SmsGatewayService smsGatewayService;
    private final EmailGatewayService emailGatewayService;
    private final PasswordEncoder passwordEncoder;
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
        return buildAuthResponse(nongHo);
    }

    public OtpResponse sendEmailOtp(String rawEmail) {
        String email = normalizeEmail(rawEmail);
        String cooldownKey = EMAIL_SEND_PREFIX + email + ":cooldown";
        if (Boolean.TRUE.equals(redis.hasKey(cooldownKey))) {
            throw new AuthException(HttpStatus.TOO_MANY_REQUESTS, "Vui lòng đợi trước khi yêu cầu OTP mới");
        }
        String countKey = EMAIL_SEND_PREFIX + email + ":hour";
        Long count = redis.opsForValue().increment(countKey);
        if (count != null && count == 1) redis.expire(countKey, 1, TimeUnit.HOURS);
        if (count != null && count > maxSends) {
            throw new AuthException(HttpStatus.TOO_MANY_REQUESTS, "Đã vượt quá số lần gửi OTP trong giờ");
        }
        String otp = "%06d".formatted(random.nextInt(1_000_000));
        redis.opsForValue().set(EMAIL_OTP_PREFIX + email, hash(otp), Duration.ofSeconds(otpTtl));
        redis.opsForValue().set(cooldownKey, "1", Duration.ofSeconds(sendCooldown));
        redis.delete(EMAIL_ATTEMPT_PREFIX + email);
        try {
            emailGatewayService.sendOtp(email, otp);
        } catch (RuntimeException exception) {
            redis.delete(EMAIL_OTP_PREFIX + email);
            throw new AuthException(HttpStatus.SERVICE_UNAVAILABLE, exception.getMessage());
        }
        return new OtpResponse("OTP đã được gửi đến email", otpTtl);
    }

    public AuthResponse verifyEmailOtp(String rawEmail, String otp) {
        String email = normalizeEmail(rawEmail);
        String attemptsKey = EMAIL_ATTEMPT_PREFIX + email;
        Long attempts = redis.opsForValue().increment(attemptsKey);
        if (attempts != null && attempts == 1) redis.expire(attemptsKey, otpTtl, TimeUnit.SECONDS);
        if (attempts != null && attempts > maxAttempts) {
            throw new AuthException(HttpStatus.TOO_MANY_REQUESTS, "Đã vượt quá số lần xác nhận OTP");
        }
        String expected = redis.opsForValue().get(EMAIL_OTP_PREFIX + email);
        if (expected == null || !MessageDigest.isEqual(
            expected.getBytes(StandardCharsets.UTF_8), hash(otp).getBytes(StandardCharsets.UTF_8))) {
            throw new AuthException(HttpStatus.UNAUTHORIZED, "OTP không hợp lệ hoặc đã hết hạn");
        }
        redis.delete(EMAIL_OTP_PREFIX + email);
        redis.delete(attemptsKey);
        NongHo nongHo = nongHoRepository.findByEmailIgnoreCase(email)
            .orElseGet(() -> nongHoRepository.save(NongHo.builder().email(email).build()));
        return buildAuthResponse(nongHo);
    }

    public AuthResponse register(RegisterRequest request) {
        if (request.hoTen() == null || request.hoTen().isBlank()) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "Vui lòng nhập họ và tên");
        }
        if (request.identifier() == null || request.identifier().isBlank()) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "Vui lòng nhập số điện thoại hoặc email");
        }
        if (request.password() == null || request.password().length() < 6) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "Mật khẩu phải từ 6 ký tự trở lên");
        }

        boolean isEmail = request.identifier().contains("@");
        String normalized = isEmail ? normalizeEmail(request.identifier()) : normalize(request.identifier());
        Optional<NongHo> existing = isEmail
            ? nongHoRepository.findByEmailIgnoreCase(normalized)
            : nongHoRepository.findBySoDienThoai(normalized);

        if (existing.isPresent() && existing.get().getMatKhau() != null && !existing.get().getMatKhau().isBlank()) {
            throw new AuthException(
                HttpStatus.CONFLICT,
                isEmail ? "Email này đã được đăng ký tài khoản" : "Số điện thoại này đã được đăng ký tài khoản"
            );
        }

        NongHo nongHo = existing.orElseGet(NongHo::new);
        if (isEmail) {
            nongHo.setEmail(normalized);
        } else {
            nongHo.setSoDienThoai(normalized);
        }
        nongHo.setHoTen(request.hoTen().trim());
        if (request.khuVuc() != null && !request.khuVuc().isBlank()) {
            nongHo.setKhuVuc(request.khuVuc().trim());
        }
        nongHo.setMatKhau(passwordEncoder.encode(request.password()));

        return buildAuthResponse(nongHoRepository.save(nongHo));
    }

    public AuthResponse loginWithPassword(LoginRequest request) {
        if (request.identifier() == null || request.identifier().isBlank()
                || request.password() == null || request.password().isEmpty()) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "Vui lòng nhập đầy đủ thông tin đăng nhập");
        }

        boolean isEmail = request.identifier().contains("@");
        String normalized = isEmail ? normalizeEmail(request.identifier()) : normalize(request.identifier());
        Optional<NongHo> found = isEmail
            ? nongHoRepository.findByEmailIgnoreCase(normalized)
            : nongHoRepository.findBySoDienThoai(normalized);

        NongHo nongHo = found.orElseThrow(
            () -> new AuthException(HttpStatus.UNAUTHORIZED, "Tài khoản hoặc mật khẩu không đúng")
        );
        if (nongHo.getMatKhau() == null || !passwordEncoder.matches(request.password(), nongHo.getMatKhau())) {
            throw new AuthException(HttpStatus.UNAUTHORIZED, "Tài khoản hoặc mật khẩu không đúng");
        }
        return buildAuthResponse(nongHo);
    }

    public AuthResponse resetPassword(ResetPasswordRequest request) {
        if (request.identifier() == null || request.identifier().isBlank()) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "Vui lòng nhập số điện thoại hoặc email");
        }
        if (request.newPassword() == null || request.newPassword().length() < 6) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "Mật khẩu phải từ 6 ký tự trở lên");
        }

        AuthResponse auth = request.identifier().contains("@")
            ? verifyEmailOtp(request.identifier(), request.otp())
            : verifyOtp(request.identifier(), request.otp());

        NongHo nongHo = nongHoRepository.findById(auth.nongHoId())
            .orElseThrow(() -> new AuthException(HttpStatus.NOT_FOUND, "Không tìm thấy tài khoản"));
        nongHo.setMatKhau(passwordEncoder.encode(request.newPassword()));
        return buildAuthResponse(nongHoRepository.save(nongHo));
    }

    private AuthResponse buildAuthResponse(NongHo nongHo) {
        return new AuthResponse(
                jwtService.generateToken(nongHo),
                "Bearer",
                jwtService.getExpirationSeconds(),
                nongHo.getId(),
                nongHo.getHoTen(),
                nongHo.getSoDienThoai(),
                nongHo.getEmail(),
                nongHo.getKhuVuc());
    }

    public static String normalize(String value) {
        if (value == null || value.isBlank()) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "Số điện thoại không hợp lệ");
        }
        String phone = value.replaceAll("[^0-9+]", "");
        if (phone.startsWith("0")) phone = "+84" + phone.substring(1);
        if (!phone.matches("^\\+[1-9][0-9]{7,14}$")) throw new AuthException(HttpStatus.BAD_REQUEST, "Số điện thoại không hợp lệ");
        return phone;
    }

    public static String normalizeEmail(String value) {
        String email = value == null ? "" : value.trim().toLowerCase(java.util.Locale.ROOT);
        if (!email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            throw new AuthException(HttpStatus.BAD_REQUEST, "Email không hợp lệ");
        }
        return email;
    }

    private String hash(String otp) {
        try {
            return java.util.HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(otp.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception exception) {
            throw new IllegalStateException(exception);
        }
    }
}
