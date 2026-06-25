package com.appdoggaebi.megaliferootback.commission.controller.dto;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 직렬화 동등성 단위테스트(무DB) — {@link CommissionStatusResponse}.
 *
 * <p>regulation 서비스의 등록/수정/삭제 응답({result, message, seq?})이 기존 LinkedHashMap 과
 * byte-identical 직렬화되는지 검증한다.
 */
class CommissionStatusResponseSerializationTest {

    private String json(Object o) {
        return DtoTestSupport.json(o);
    }

    @Test
    @DisplayName("등록 성공: {result, message, seq}")
    void okWithSeq_matches() {
        Map<String, Object> old = new LinkedHashMap<>();
        old.put("result", true);
        old.put("message", "등록 완료 (SEQ 42)");
        old.put("seq", 42);

        assertThat(json(CommissionStatusResponse.okWithSeq("등록 완료 (SEQ 42)", 42))).isEqualTo(json(old));
    }

    @Test
    @DisplayName("수정/삭제 성공: {result, message}")
    void ok_matches() {
        Map<String, Object> old = new LinkedHashMap<>();
        old.put("result", true);
        old.put("message", "SEQ 7 삭제 완료");

        assertThat(json(CommissionStatusResponse.ok("SEQ 7 삭제 완료"))).isEqualTo(json(old));
    }

    @Test
    @DisplayName("에러: {result, message} (seq 생략)")
    void error_matches() {
        Map<String, Object> old = new LinkedHashMap<>();
        old.put("result", false);
        old.put("message", "SEQ 99 없음");

        assertThat(json(CommissionStatusResponse.error("SEQ 99 없음"))).isEqualTo(json(old));
    }
}
