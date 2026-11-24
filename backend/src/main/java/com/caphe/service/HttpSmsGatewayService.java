package com.caphe.service;

import java.util.LinkedHashMap;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

@Service
@RequiredArgsConstructor
public class HttpSmsGatewayService implements SmsGatewayService {
    private final RestClient.Builder restClientBuilder;

    @Value("${auth.sms.provider-url:}")
    private String providerUrl;

    @Value("${auth.sms.api-key:}")
    private String apiKey;

    @Value("${auth.sms.secret-key:}")
    private String secretKey;

    @Value("${auth.sms.template:%s la ma xac minh dang ky Baotrixemay cua ban}")
    private String template;

    @Value("${auth.sms.sms-type:2}")
    private String smsType;

    @Value("${auth.sms.brandname:Baotrixemay}")
    private String brandname;

    @Value("${auth.sms.is-unicode:0}")
    private String isUnicode;

    @Value("${auth.sms.sandbox:0}")
    private String sandbox;

    @Override
    public void sendOtp(String phoneNumber, String otp) {
        if (providerUrl == null || providerUrl.isBlank()
            || apiKey == null || apiKey.isBlank()
            || secretKey == null || secretKey.isBlank()) {
            throw new IllegalStateException(
                "Chưa cấu hình eSMS gateway. Điền SMS_PROVIDER_URL, SMS_PROVIDER_API_KEY, "
                    + "và SMS_PROVIDER_SECRET_KEY.");
        }
        String content;
        if (template != null && !template.isBlank()) {
            content = template.contains("%s") ? String.format(template, otp) : template.replace("{otp}", otp);
        } else {
            content = otp + " la ma xac minh dang ky Baotrixemay cua ban";
        }
        String effectiveBrandname = (brandname != null && !brandname.isBlank()) ? brandname : "Baotrixemay";
        Map<String, String> request = new LinkedHashMap<>();
        request.put("ApiKey", apiKey);
        request.put("SecretKey", secretKey);
        request.put("Phone", toLocalPhoneNumber(phoneNumber));
        request.put("Content", content);
        request.put("SmsType", smsType);
        request.put("Brandname", effectiveBrandname);
        request.put("IsUnicode", isUnicode);
        request.put("Sandbox", sandbox);

        Map<?, ?> response = restClientBuilder.build().post()
            .uri(providerUrl)
            .contentType(MediaType.APPLICATION_JSON)
            .body(request)
            .retrieve()
            .body(Map.class);

        if (response == null || !"100".equals(String.valueOf(response.get("CodeResult")))) {
            throw new IllegalStateException("eSMS từ chối yêu cầu gửi OTP: " + response);
        }
    }

    private String toLocalPhoneNumber(String phoneNumber) {
        if (phoneNumber.startsWith("+84")) {
            return "0" + phoneNumber.substring(3);
        }
        return phoneNumber;
    }
}
