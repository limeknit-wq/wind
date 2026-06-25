package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import io.swagger.v3.oas.annotations.media.Schema;

import java.util.List;

/**
 * 수수료관리 컨트롤러-레이어 공통 응답 래퍼 (record, Lombok 미사용).
 *
 * <p>기존 컨트롤러가 {@code LinkedHashMap} 으로 손수 만들던 {@code {result, message?, content, totalElements?}}
 * envelope 을 타입드로 대체한다. 필드 선언 순서(result→message→content→totalElements)와
 * {@link JsonInclude.Include#NON_NULL} 정책으로 기존 분기별 JSON shape 을 byte-identical 하게 재현한다:
 * <ul>
 *   <li>성공+메시지: {@code success(msg, rows)} → {result, message, content, totalElements}</li>
 *   <li>성공(메시지 없음): {@code success(rows)} → {result, content, totalElements}</li>
 *   <li>에러: {@code error(msg)} → {result, message, content} (totalElements 생략)</li>
 * </ul>
 *
 * @param <T> content 행(row) 타입.
 */
@JsonInclude(JsonInclude.Include.NON_NULL)
@Schema(description = "수수료 공통 응답 래퍼 {result, message?, content, totalElements?}")
public record CommissionApiResponse<T>(
        Boolean result,
        String message,
        List<T> content,
        Long totalElements
) {
    /** 성공: {result:true, content, totalElements}. (message 없음) */
    public static <T> CommissionApiResponse<T> success(List<T> content) {
        return new CommissionApiResponse<>(true, null, content, (long) content.size());
    }

    /** 성공: {result:true, message, content, totalElements}. */
    public static <T> CommissionApiResponse<T> success(String message, List<T> content) {
        return new CommissionApiResponse<>(true, message, content, (long) content.size());
    }

    /** 성공(페이지네이션): {result:true, message, content, totalElements} — totalElements 를 명시(=content.size() 아님). */
    public static <T> CommissionApiResponse<T> page(String message, List<T> content, long totalElements) {
        return new CommissionApiResponse<>(true, message, content, totalElements);
    }

    /** 에러: {result:false, message, content:[]}. (totalElements 생략) */
    public static <T> CommissionApiResponse<T> error(String message) {
        return new CommissionApiResponse<>(false, message, List.of(), null);
    }

    /** 에러(페이지네이션 응답용): {result:false, message, content:[], totalElements:0}. */
    public static <T> CommissionApiResponse<T> errorWithTotal(String message) {
        return new CommissionApiResponse<>(false, message, List.of(), 0L);
    }
}
