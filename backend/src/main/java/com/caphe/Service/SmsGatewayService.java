package com.caphe.service;

public interface SmsGatewayService {
    void sendOtp(String phoneNumber, String otp);
}
