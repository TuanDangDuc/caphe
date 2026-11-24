package com.caphe.exception;

import java.sql.SQLException;
import java.util.Map;
import java.util.stream.Collectors;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class GlobalExceptionHandler {

    private Map<String, String> errorResponse(String msg) {
        String safeMsg = msg != null ? msg : "";
        return Map.of("message", safeMsg, "error", safeMsg);
    }

    @ExceptionHandler(AuthException.class)
    public ResponseEntity<Map<String, String>> handleAuth(AuthException exception) {
        return ResponseEntity.status(exception.getStatus()).body(errorResponse(exception.getMessage()));
    }

    @ExceptionHandler(AccessDeniedException.class)
    @ResponseStatus(HttpStatus.FORBIDDEN)
    public Map<String, String> handleAccessDenied(AccessDeniedException exception) {
        return errorResponse("Không có quyền thực hiện thao tác này");
    }

    @ExceptionHandler(ResourceNotFoundException.class)
    @ResponseStatus(HttpStatus.NOT_FOUND)
    public Map<String, String> handleNotFound(ResourceNotFoundException exception) {
        return errorResponse(exception.getMessage());
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Map<String, String> handleValidation(MethodArgumentNotValidException exception) {
        String message = exception.getBindingResult().getFieldErrors().stream()
            .map(error -> error.getField() + ": " + error.getDefaultMessage())
            .collect(Collectors.joining(", "));
        return errorResponse(message);
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Map<String, String> handleUnreadableJson(HttpMessageNotReadableException exception) {
        return errorResponse("Dữ liệu gửi lên không đúng định dạng");
    }

    @ExceptionHandler(Exception.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public Map<String, String> handleGeneralException(Exception exception) {
        if (isInternalInfrastructureError(exception)) {
            return errorResponse("Lỗi hệ thống, vui lòng thử lại sau");
        }
        return errorResponse(exception.getMessage() != null ? exception.getMessage() : "Lỗi hệ thống");
    }

    private boolean isInternalInfrastructureError(Throwable ex) {
        for (Throwable cur = ex; cur != null; cur = cur.getCause()) {
            if (cur instanceof SQLException) {
                return true;
            }
            String className = cur.getClass().getName();
            if (className.startsWith("org.springframework.dao.")
                    || className.startsWith("org.springframework.jdbc.")
                    || className.startsWith("org.hibernate.")
                    || className.startsWith("jakarta.persistence.")
                    || className.startsWith("org.postgresql.")) {
                return true;
            }
        }
        return false;
    }
}
