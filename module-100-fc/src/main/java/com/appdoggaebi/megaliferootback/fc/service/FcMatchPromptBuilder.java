package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomerContact;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcProfileResponse;

import java.time.LocalDate;
import java.time.Period;
import java.time.format.DateTimeFormatter;
import java.util.List;

/**
 * 영업궁합 분석용 Gemini 프롬프트 빌더. FC 본인 + 고객 + 최근 접촉 30건 +
 * traits 11후보 / 상품 7후보 enum 강제 + 결측 "미지정" 정책.
 */
public final class FcMatchPromptBuilder {

    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd");
    private static final DateTimeFormatter DT_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private FcMatchPromptBuilder() {}

    public static String build(FcProfileResponse fc, FcCustomer customer, List<FcCustomerContact> recentContacts) {
        StringBuilder sb = new StringBuilder(2048);
        sb.append("당신은 한국 보험 영업 컨설팅 전문가입니다.\n")
          .append("설계사(FC)와 잠재 고객 정보를 보고 영업 매칭 분석을 JSON 으로만 응답하세요.\n")
          .append("마크다운 코드블록 없이 순수 JSON 만 출력.\n\n");

        sb.append("[설계사(FC) 정보]\n")
          .append("- 이름: ").append(blankToUnknown(fc.name())).append('\n')
          .append("- 생년월일: ").append(formatBirthYmd(fc.birthDate())).append('\n')
          .append("- 직책: ").append(blankToUnknown(fc.position())).append("\n\n");

        sb.append("[잠재 고객 정보]\n")
          .append("- 이름: ").append(blankToUnknown(customer.getName())).append('\n')
          .append("- 생년월일: ").append(formatBirthLocal(customer.getBirthDate())).append('\n')
          .append("- 음력/양력: ").append(blankToUnknown(customer.getCalendarType())).append('\n')
          .append("- 태어난 시각: ").append(formatBirthTime(customer.getBirthHour(), customer.getBirthMinute())).append('\n')
          .append("- 성별: ").append(blankToUnknown(customer.getGender())).append('\n')
          .append("- 직업: ").append(blankToUnknown(customer.getOccupation())).append('\n')
          .append("- 지역: ").append(blankToUnknown(customer.getRegion())).append('\n')
          .append("- 진행상태: ").append(blankToUnknown(customer.getProgressStatus())).append('\n')
          .append("- 등록일: ").append(customer.getRegisteredAt() != null
                  ? customer.getRegisteredAt().toLocalDate().format(DATE_FMT) : "미지정").append('\n')
          .append("- DB유형: ").append(blankToUnknown(customer.getDbTypeCode())).append('\n')
          .append("- 즐겨찾기: ").append("T".equals(customer.getFavoriteYn()) ? "Y" : "N").append("\n\n");

        sb.append("[최근 접촉 이력 (최근 30건, 신규→과거 순)]\n");
        if (recentContacts == null || recentContacts.isEmpty()) {
            sb.append("없음\n");
        } else {
            int idx = 1;
            for (FcCustomerContact c : recentContacts) {
                sb.append(idx++).append(". [")
                  .append(c.getContactedAt() != null ? c.getContactedAt().format(DT_FMT) : "미지정")
                  .append(" · ").append(blankToUnknown(c.getContactType())).append("] ")
                  .append(blankToUnknown(c.getContent())).append('\n');
                if (idx > 30) break;
            }
        }
        sb.append('\n');

        sb.append("""
                [평가 기준]
                - expectedSuccessRate (0~100, 정수): 이 고객이 실제로 보험에 가입할 가능성.
                  진행상태·접촉 빈도·관심 명확성·반응 적극성 기반. 정보가 부족하면 50 근처 보수적으로.
                - matchScore (0~100, 정수): 설계사 본인과 이 고객의 영업 케미.
                  나이대·직업 적합도 기반. 정보가 부족하면 50 근처 보수적으로.
                - traits: 아래 11개 중 2~3개 선택 (반드시 이 목록에서만):
                  데이터 중심 / 감정 중심 / 신중형 / 즉흥형 / 관계 지향 / 실리 지향 /
                  장기 계획형 / 즉시 결정형 / 비교 검토형 / 품질 우선 / 보장 범위 우선
                - productSuggestion: 아래 7개 중 1~3개 콤마로 (반드시 이 목록에서만):
                  건강보험 / 종신보험 / 정기보험 / 암보험 / 실손보험 / 운전자보험 / 저축/연금보험
                - strategy: 영업 접근 전략 한 문장 (~60자, 구체적 행동 1~2개 포함)
                - caution: 영업 시 피해야 할 행동 한 문장 (~60자)

                [출력 — 반드시 아래 JSON 만, 다른 설명 X]
                {
                  "expectedSuccessRate": 75,
                  "matchScore": 82,
                  "traits": ["데이터 중심", "신중형"],
                  "productSuggestion": "건강보험, 종신보험",
                  "strategy": "수치 기반 제안과 비교 자료 제공",
                  "caution": "즉흥 제안이나 할인 강조는 신중하게"
                }
                """);
        return sb.toString();
    }

    private static String blankToUnknown(String s) {
        return (s == null || s.isBlank()) ? "미지정" : s;
    }

    /** "19850315" → "1985-03-15 (만 N세)". */
    private static String formatBirthYmd(String yyyymmdd) {
        if (yyyymmdd == null || yyyymmdd.isBlank() || yyyymmdd.length() != 8) return "미지정";
        try {
            LocalDate d = LocalDate.parse(yyyymmdd, DateTimeFormatter.ofPattern("yyyyMMdd"));
            int age = Period.between(d, LocalDate.now()).getYears();
            return d.format(DATE_FMT) + " (만 " + age + "세)";
        } catch (Exception e) {
            return "미지정";
        }
    }

    private static String formatBirthLocal(LocalDate d) {
        if (d == null) return "미지정";
        int age = Period.between(d, LocalDate.now()).getYears();
        return d.format(DATE_FMT) + " (만 " + age + "세)";
    }

    /** 시/분 → "HH:mm". 둘 다 null 이면 "미지정". 한쪽만 있어도 다른 쪽 0 으로 채워 표기. */
    private static String formatBirthTime(Integer hour, Integer minute) {
        if (hour == null && minute == null) return "미지정";
        int h = hour == null ? 0 : hour;
        int m = minute == null ? 0 : minute;
        return String.format("%02d:%02d", h, m);
    }
}
