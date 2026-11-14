package com.caphe.util;

import com.caphe.config.NongHoUserDetails;
import com.caphe.exception.AuthException;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

public final class SecurityUtils {
    private SecurityUtils() {}

    public static UUID getCurrentNongHoId() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof NongHoUserDetails details) {
            return details.nongHoId();
        }
        throw new AuthException(HttpStatus.UNAUTHORIZED, "Người dùng chưa xác thực");
    }
}
