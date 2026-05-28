package com.appdoggaebi.megaliferootback.fc.common;

import org.springframework.data.domain.Page;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 프론트 axios 인터셉터(src/api/client.ts)가 기대하는 표준 응답 래퍼.
 *
 * 인터셉터가 자동 언래핑하는 구조:
 * - 단순: { result, message, content }
 * - 페이지: { result, message, content, totalElements, totalPages, currentPage }
 * - 에러:  { result: false, message, content: null }
 *
 * 인터셉터가 result=false면 reject하므로 에러 응답은 반드시 result=false로.
 */
public final class FcApiResponse {

    private FcApiResponse() {}

    public static Map<String, Object> ok(Object content) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("result", true);
        body.put("message", "OK");
        body.put("content", content);
        return body;
    }

    public static <T> Map<String, Object> page(Page<T> page) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("result", true);
        body.put("message", "OK");
        body.put("content", page.getContent());
        body.put("totalElements", page.getTotalElements());
        body.put("totalPages", page.getTotalPages());
        body.put("currentPage", page.getNumber());
        return body;
    }

    /** Spring Page 없이 외부에서 받은 페이지 메타로 응답 — rc-proxy 응답 등에 사용. */
    public static <T> Map<String, Object> page(java.util.List<T> content, long totalElements, int totalPages, int currentPage) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("result", true);
        body.put("message", "OK");
        body.put("content", content);
        body.put("totalElements", totalElements);
        body.put("totalPages", totalPages);
        body.put("currentPage", currentPage);
        return body;
    }

    public static Map<String, Object> error(String message) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("result", false);
        body.put("message", message);
        body.put("content", null);
        return body;
    }
}
