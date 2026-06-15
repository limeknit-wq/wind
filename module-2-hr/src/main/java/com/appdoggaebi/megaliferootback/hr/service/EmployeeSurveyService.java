package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto3_EmployeeSurvey;
import com.appdoggaebi.megaliferootback.hr.domain.dto.EmployeeSurveyCreateRequest;
import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeSurvey;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeeSurvey;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeeSurveyPage;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeSurveyQdslRepository;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.List;

/**
 * 설계사 자가설문 등록/조회/삭제 서비스.
 *
 * <p>객관식/주관식 응답은 {@code 응답JSON}({"part1":[..],"part2":[..],"q13":"..","q14":".."})에
 * 직렬화해 저장하고, 상세 조회 시 다시 파싱해 돌려준다.
 */
@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class EmployeeSurveyService {

    private final EmployeeSurveyQdslRepository repository;
    private final ObjectMapper objectMapper;

    /** 설문 응답 등록. */
    @Transactional
    public ResponseEmployeeSurvey create(EmployeeSurveyCreateRequest req) {
        if (!StringUtils.hasText(req.getApplicantName())) {
            return ResponseEmployeeSurvey.fail("성명은 필수입니다.");
        }
        String responseJson = buildResponseJson(req);
        EmployeeSurvey entity = EmployeeSurvey.create(
                req.getApplicantName().trim(), req.getPhone(),
                req.getCareerYears(), req.getCareerMonths(),
                req.getCurrentAffiliation(), req.getDesiredBranch(),
                req.getWrittenDate(), req.getEmployeeCode(),
                responseJson, req.isAgreedPrivacy());
        EmployeeSurvey saved = repository.save(entity);
        return ResponseEmployeeSurvey.ok("등록 성공", toDetailDto(saved));
    }

    /** 목록 조회. */
    public ResponseEmployeeSurveyPage search(String applicantName,
                                             String writtenDateFrom, String writtenDateTo,
                                             Pageable pageable) {
        ResponseEmployeeSurveyPage response = new ResponseEmployeeSurveyPage();
        try {
            Page<EmployeeSurvey> page = repository.searchPage(
                    applicantName, writtenDateFrom, writtenDateTo, pageable);
            List<Dto3_EmployeeSurvey> content = page.getContent().stream()
                    .map(this::toListDto)
                    .toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(content);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(pageable.getPageSize());
            response.setCurrentPage(pageable.getPageNumber());
        } catch (Exception e) {
            log.error("설계사 자가설문 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /** 단건 상세 조회. */
    public ResponseEmployeeSurvey detail(Long id) {
        return repository.findActiveById(id)
                .map(e -> ResponseEmployeeSurvey.ok("조회 성공", toDetailDto(e)))
                .orElseGet(() -> ResponseEmployeeSurvey.fail("설문을 찾을 수 없습니다."));
    }

    /** 소프트 삭제. */
    @Transactional
    public ResponseEmployeeSurvey delete(Long id) {
        return repository.findActiveById(id)
                .map(e -> {
                    e.markDeleted();
                    repository.save(e);
                    return ResponseEmployeeSurvey.ok("삭제 성공", null);
                })
                .orElseGet(() -> ResponseEmployeeSurvey.fail("설문을 찾을 수 없습니다."));
    }

    // ── 매핑 ──

    private Dto3_EmployeeSurvey toListDto(EmployeeSurvey e) {
        Dto3_EmployeeSurvey dto = new Dto3_EmployeeSurvey();
        dto.setId(e.getId());
        dto.setApplicantName(e.getApplicantName());
        dto.setPhone(e.getPhone());
        dto.setCareerYears(e.getCareerYears());
        dto.setCareerMonths(e.getCareerMonths());
        dto.setCareerText(buildCareerText(e.getCareerYears(), e.getCareerMonths()));
        dto.setCurrentAffiliation(e.getCurrentAffiliation());
        dto.setDesiredBranch(e.getDesiredBranch());
        dto.setWrittenDate(e.getWrittenDate());
        dto.setEmployeeCode(e.getEmployeeCode());
        dto.setAgreedYn(e.getAgreedYn());
        dto.setRegisteredAt(e.getRegisteredAt() == null ? null : e.getRegisteredAt().toString());
        return dto;
    }

    private Dto3_EmployeeSurvey toDetailDto(EmployeeSurvey e) {
        Dto3_EmployeeSurvey dto = toListDto(e);
        parseResponseJson(e.getResponseJson(), dto);
        return dto;
    }

    private String buildCareerText(Integer years, Integer months) {
        if (years == null && months == null) return "";
        StringBuilder sb = new StringBuilder();
        if (years != null) sb.append(years).append("년");
        if (months != null) {
            if (sb.length() > 0) sb.append(" ");
            sb.append(months).append("개월");
        }
        return sb.toString();
    }

    private String buildResponseJson(EmployeeSurveyCreateRequest req) {
        ObjectNode root = objectMapper.createObjectNode();
        root.set("part1", toIntArray(req.getPart1()));
        root.set("part2", toIntArray(req.getPart2()));
        root.put("q13", req.getQ13() == null ? "" : req.getQ13());
        root.put("q14", req.getQ14() == null ? "" : req.getQ14());
        try {
            return objectMapper.writeValueAsString(root);
        } catch (Exception e) {
            log.error("응답JSON 직렬화 실패", e);
            return "{}";
        }
    }

    private ArrayNode toIntArray(List<Integer> values) {
        ArrayNode arr = objectMapper.createArrayNode();
        if (values != null) {
            for (Integer v : values) {
                if (v == null) arr.addNull();
                else arr.add(v);
            }
        }
        return arr;
    }

    private void parseResponseJson(String json, Dto3_EmployeeSurvey dto) {
        if (!StringUtils.hasText(json)) return;
        try {
            JsonNode root = objectMapper.readTree(json);
            dto.setPart1(readIntList(root.get("part1")));
            dto.setPart2(readIntList(root.get("part2")));
            dto.setQ13(root.hasNonNull("q13") ? root.get("q13").asText() : "");
            dto.setQ14(root.hasNonNull("q14") ? root.get("q14").asText() : "");
        } catch (Exception e) {
            log.error("응답JSON 파싱 실패 (id 무관, 원문 보존): {}", json, e);
        }
    }

    private List<Integer> readIntList(JsonNode node) {
        List<Integer> result = new ArrayList<>();
        if (node != null && node.isArray()) {
            for (JsonNode n : node) {
                result.add(n.isNull() ? null : n.asInt());
            }
        }
        return result;
    }
}
