package com.appdoggaebi.megaliferootback.commission.controller.dto;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * STEP 3b 1차 게이트 — 직렬화 동등성 단위테스트(무DB).
 *
 * <p>기존 컨트롤러가 {@code LinkedHashMap} 으로 만들던 envelope 와 신규 {@link CommissionApiResponse}
 * record 가 동일 값에 대해 <b>byte-identical</b> JSON 을 생성하는지 검증한다. transfer-fund 그룹
 * 5개 엔드포인트가 사용하는 모든 분기(성공+메시지 / 성공 / 에러)를 커버한다.
 */
class CommissionApiResponseSerializationTest {

    private String oldJson(Object map) {
        return DtoTestSupport.json(map);
    }

    private String newJson(Object record) {
        return DtoTestSupport.json(record);
    }

    @Test
    @DisplayName("성공+메시지 (getTransferFundSummary 성공 분기): {result,message,content,totalElements}")
    void successWithMessage_matches() {
        List<Map<String, String>> rows = List.of(
                row("partnerCompany", "교보생명", "amount", "1000"),
                row("partnerCompany", "삼성생명", "amount", "2000"));

        // old: response.put result/message/content/totalElements
        Map<String, Object> old = new LinkedHashMap<>();
        old.put("result", true);
        old.put("message", "조회 성공");
        old.put("content", rows);
        old.put("totalElements", rows.size());

        CommissionApiResponse<Map<String, String>> neo = CommissionApiResponse.success("조회 성공", rows);

        assertThat(newJson(neo)).isEqualTo(oldJson(old));
    }

    @Test
    @DisplayName("성공(메시지 없음) (getSpecTable/InsurerDetail 등): {result,content,totalElements}")
    void successWithoutMessage_matches() {
        Map<String, Object> r1 = new LinkedHashMap<>();
        r1.put("partnerCompany", "교보생명");
        r1.put("insurerName", "교보생명");
        r1.put("firstPremium", 12345L);
        List<Map<String, Object>> rows = List.of(r1);

        Map<String, Object> old = new LinkedHashMap<>();
        old.put("result", true);
        old.put("content", rows);
        old.put("totalElements", rows.size());

        CommissionApiResponse<Map<String, Object>> neo = CommissionApiResponse.success(rows);

        assertThat(newJson(neo)).isEqualTo(oldJson(old));
    }

    @Test
    @DisplayName("에러 분기 (모든 transfer-fund 메서드): {result,message,content}")
    void error_matches() {
        Map<String, Object> old = new LinkedHashMap<>();
        old.put("result", false);
        old.put("message", "DB 연결 실패");
        old.put("content", List.of());

        CommissionApiResponse<Map<String, Object>> neo = CommissionApiResponse.error("DB 연결 실패");

        assertThat(newJson(neo)).isEqualTo(oldJson(old));
    }

    @Test
    @DisplayName("빈 성공 결과: {result,content:[],totalElements:0}")
    void emptySuccess_matches() {
        Map<String, Object> old = new LinkedHashMap<>();
        old.put("result", true);
        old.put("content", List.of());
        old.put("totalElements", 0);

        CommissionApiResponse<Map<String, Object>> neo = CommissionApiResponse.success(List.of());

        assertThat(newJson(neo)).isEqualTo(oldJson(old));
    }

    @Test
    @DisplayName("페이지네이션 성공 (findPaymentDetailRawResponse): totalElements≠content.size()")
    void page_matches() {
        Map<String, Object> r1 = new LinkedHashMap<>();
        r1.put("policyNumber", "P1");
        List<Map<String, Object>> sublist = List.of(r1); // 페이지 1건

        Map<String, Object> old = new LinkedHashMap<>();
        old.put("result", true);
        old.put("message", "조회 성공");
        old.put("content", sublist);
        old.put("totalElements", 137); // 전체 137건 중 1건만 반환

        assertThat(newJson(CommissionApiResponse.page("조회 성공", sublist, 137))).isEqualTo(oldJson(old));
    }

    @Test
    @DisplayName("페이지네이션 에러 (payment 계열): {result,message,content:[],totalElements:0}")
    void errorWithTotal_matches() {
        Map<String, Object> old = new LinkedHashMap<>();
        old.put("result", false);
        old.put("message", "쿼리 실패");
        old.put("content", List.of());
        old.put("totalElements", 0);

        assertThat(newJson(CommissionApiResponse.errorWithTotal("쿼리 실패"))).isEqualTo(oldJson(old));
    }

    private static Map<String, String> row(String k1, String v1, String k2, String v2) {
        Map<String, String> m = new LinkedHashMap<>();
        m.put(k1, v1);
        m.put(k2, v2);
        return m;
    }
}
