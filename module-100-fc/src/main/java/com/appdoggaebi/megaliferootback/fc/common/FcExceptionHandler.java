package com.appdoggaebi.megaliferootback.fc.common;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;

/**
 * FC 모듈 컨트롤러 전용 예외 처리.
 * basePackages 한정으로 다른 모듈 컨트롤러는 건드리지 않음.
 */
@ControllerAdvice(basePackages = "com.appdoggaebi.megaliferootback.fc")
public class FcExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(FcExceptionHandler.class);

    @ExceptionHandler(ResponseStatusException.class)
    public ResponseEntity<Map<String, Object>> handleStatus(ResponseStatusException ex) {
        String reason = ex.getReason() != null ? ex.getReason() : ex.getStatusCode().toString();
        return ResponseEntity.status(ex.getStatusCode()).body(FcApiResponse.error(reason));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, Object>> handleBadRequest(IllegalArgumentException ex) {
        return ResponseEntity.badRequest().body(FcApiResponse.error(ex.getMessage()));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String, Object>> handleGeneric(Exception ex) {
        log.error("[fc] unhandled: {}", ex.toString(), ex);
        return ResponseEntity.status(500).body(FcApiResponse.error(ex.getMessage()));
    }
}
