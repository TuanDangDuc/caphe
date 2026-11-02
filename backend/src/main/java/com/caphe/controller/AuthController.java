package com.caphe.controller;

import com.caphe.dto.AuthResponse;
import com.caphe.dto.OtpResponse;
import com.caphe.dto.SendOtpRequest;
import com.caphe.dto.VerifyOtpRequest;
import com.caphe.service.OtpAuthService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {
    private final OtpAuthService otpAuthService;

    @PostMapping("/otp/send")
    public OtpResponse sendOtp(@Valid @RequestBody SendOtpRequest request) {
        return otpAuthService.sendOtp(request.soDienThoai());
    }

    @PostMapping("/otp/verify")
    public AuthResponse verifyOtp(@Valid @RequestBody VerifyOtpRequest request) {
        return otpAuthService.verifyOtp(request.soDienThoai(), request.otp());
    }
}
