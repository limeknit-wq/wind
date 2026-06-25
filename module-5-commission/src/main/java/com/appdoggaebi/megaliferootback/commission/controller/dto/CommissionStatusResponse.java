package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import io.swagger.v3.oas.annotations.media.Schema;

/**
 * 수수료관리 등록/수정/삭제 등 상태성 응답 래퍼 (record, Lombok 미사용).
 *
 * <p>기존 컨트롤러/서비스가 {@code LinkedHashMap} 으로 만들던 {@code {result, message, seq?}} 응답을
 * 타입드로 대체한다. 필드 선언 순서(result→message→seq)와 {@link JsonInclude.Include#NON_NULL}
 * 정책으로 분기별 JSON shape 을 byte-identical 하게 재현한다:
 * <ul>
 *   <li>등록 성공: {@code okWithSeq(msg, seq)} → {result, message, seq}</li>
 *   <li>수정/삭제 성공: {@code ok(msg)} → {result, message}</li>
 *   <li>에러: {@code error(msg)} → {result, message}</li>
 * </ul>
 */
@JsonInclude(JsonInclude.Include.NON_NULL)
@Schema(description = "수수료 상태성 응답 래퍼 {result, message, seq?}")
public record CommissionStatusResponse(
        Boolean result,
        String message,
        Integer seq
) {
    /** 성공: {result:true, message}. */
    public static CommissionStatusResponse ok(String message) {
        return new CommissionStatusResponse(true, message, null);
    }

    /** 성공(등록): {result:true, message, seq}. */
    public static CommissionStatusResponse okWithSeq(String message, Integer seq) {
        return new CommissionStatusResponse(true, message, seq);
    }

    /** 에러: {result:false, message}. */
    public static CommissionStatusResponse error(String message) {
        return new CommissionStatusResponse(false, message, null);
    }
}
