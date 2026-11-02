package com.caphe.service;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class SmtpEmailGatewayService implements EmailGatewayService {
    private final JavaMailSender mailSender;

    @Value("${auth.otp.email.from:${spring.mail.username:}}")
    private String from;

    @Value("${auth.otp.email.subject:Mã OTP đăng nhập}")
    private String subject;

    @Value("${auth.otp.email.body-template:Mã OTP đăng nhập của bạn là %s. Mã có hiệu lực trong %s giây.}")
    private String bodyTemplate;

    @Value("${auth.otp.ttl-seconds:300}")
    private long otpTtl;

    @Override
    public void sendOtp(String email, String otp) {
        if (from == null || from.isBlank()) {
            throw new IllegalStateException(
                "Chưa cấu hình email gửi OTP. Điền MAIL_USERNAME hoặc AUTH_OTP_EMAIL_FROM.");
        }
        SimpleMailMessage message = new SimpleMailMessage();
        message.setFrom(from);
        message.setTo(email);
        message.setSubject(subject);
        message.setText(bodyTemplate.formatted(otp, otpTtl));
        mailSender.send(message);
    }
}
