package com.appdoggaebi.megaliferootback.commission.controller.dto;

import com.fasterxml.jackson.databind.JsonNode;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

class CommissionUploadResultResponseTest {

    @Test
    void mapsLegacyUploadResultToFrontendContractFields() {
        Map<String, Object> legacy = new LinkedHashMap<>();
        legacy.put("result", true);
        legacy.put("message", "업로드 완료: 성공 2건, 스킵 1건");
        legacy.put("successCount", 2);
        legacy.put("skipCount", 1);
        legacy.put("errors", List.of("행 4: 보험사코드가 없습니다"));

        CommissionUploadResultResponse response = CommissionUploadResultResponse.fromLegacy(
                "upload-123",
                legacy
        );

        assertThat(response.result()).isTrue();
        assertThat(response.message()).isEqualTo("업로드 완료: 성공 2건, 스킵 1건");
        assertThat(response.uploadId()).isEqualTo("upload-123");
        assertThat(response.totalRows()).isEqualTo(3);
        assertThat(response.successRows()).isEqualTo(2);
        assertThat(response.failedRows()).isEqualTo(1);
        assertThat(response.errors().size()).isEqualTo(1);
        assertThat(response.errors().get(0).rowNumber()).isEqualTo(4);
        assertThat(response.errors().get(0).message()).isEqualTo("보험사코드가 없습니다");
    }

    @Test
    void serializesStructuredUploadResultWithoutLegacyCountKeys() {
        CommissionUploadResultResponse response = new CommissionUploadResultResponse(
                true,
                "업로드 완료",
                "upload-123",
                3,
                2,
                1,
                List.of(new UploadErrorRowResponse(4, null, "보험사코드가 없습니다", null))
        );

        JsonNode json = DtoTestSupport.tree(response);

        assertThat(json.get("result").asBoolean()).isTrue();
        assertThat(json.get("message").asText()).isEqualTo("업로드 완료");
        assertThat(json.get("uploadId").asText()).isEqualTo("upload-123");
        assertThat(json.get("totalRows").asInt()).isEqualTo(3);
        assertThat(json.get("successRows").asInt()).isEqualTo(2);
        assertThat(json.get("failedRows").asInt()).isEqualTo(1);
        assertThat(json.get("errors").get(0).get("rowNumber").asInt()).isEqualTo(4);
        assertThat(json.get("errors").get(0).get("message").asText()).isEqualTo("보험사코드가 없습니다");
        assertThat(json.has("successCount")).isFalse();
        assertThat(json.has("skipCount")).isFalse();
    }
}
