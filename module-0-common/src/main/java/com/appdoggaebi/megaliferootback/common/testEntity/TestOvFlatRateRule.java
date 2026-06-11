package com.appdoggaebi.megaliferootback.common.testEntity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * OV 정률규정 테스트 엔티티.
 * SP(TEST_P_수수료상세_사원_CJLIFE)에서 OV산출방식 분기에 사용.
 *
 * OV산출방식 enum:
 *   '차감' = 기존 (상위자지급율 - 하위자지급율)
 *   '정률' = 고정 비율 (FC지급액/환산보험료/수입금액 × OV비율%)
 *
 * OV기준 enum:
 *   'FC지급액'   = FC 수수료 지급액 기준
 *   '환산보험료'  = 환산보험료 기준
 *   '수입금액'   = 원수사 수입수수료 기준
 *
 * OV수령자 결정:
 *   OV수령자직책이 있으면 → 해당 조직의 현재 팀장/지점장/본부장 자동 조회 (인사이동 자동 반영)
 *   OV수령자직책이 NULL이면 → OV수령자코드(특정 사원) 직접 사용 (시기별 수령자 변경 등 특수 케이스)
 */
@Entity
@Table(name = "TEST_OV_정률규정")
@Getter
@Setter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class TestOvFlatRateRule {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "규정단위", length = 10)
    private String ruleUnit;

    /** 대상 지점코드 */
    @Column(name = "지점코드", length = 15, nullable = false)
    private String storeCode;

    /** 특정 FC 지정 (null이면 지점 전체) */
    @Column(name = "FC코드", length = 15)
    private String fcCode;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "조직명", length = 30)
    private String orgName;

    @Column(name = "FC명", length = 20)
    private String fcName;

    @Column(name = "보종", length = 10)
    private String productCategory;

    /** 보험사코드 (보험사별 비율 다를 경우, null이면 전체) */
    @Column(name = "보험사코드", length = 50)
    private String insuranceCompanyCode;

    @Column(name = "적용구분", length = 10)
    private String applyType;

    /** 적용 시작일 (YYYYMMDD) */
    @Column(name = "시작일", length = 8, nullable = false)
    private String startDate;

    /** 적용 종료일 (YYYYMMDD, 기본 99991231=무기한) */
    @Column(name = "종료일", length = 8, nullable = false)
    private String endDate;

    /** OV 비율 (%) */
    @Column(name = "OV비율", precision = 18, scale = 10, nullable = false)
    private BigDecimal ovRate;

    /** OV 계산 기준: 'FC지급액', '환산보험료', '수입금액' */
    @Column(name = "OV기준", length = 10, nullable = false)
    private String ovBasis;

    /** OV 산출 방식: '정률', 향후 '정액','구간별' 등 확장 */
    @Column(name = "OV산출방식", length = 10, nullable = false)
    private String ovCalcMethod;

    /** OV 수령자 사원코드 */
    @Column(name = "OV수령자코드", length = 15)
    private String ovRecipientCode;

    /** OV 수령자 직책: '팀장','지점장','본부장' */
    @Column(name = "OV수령자직책", length = 10)
    private String ovRecipientPosition;

    @Column(name = "OV수령자명", length = 20)
    private String ovRecipientName;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "사용여부", length = 1)
    private String useYn;

    @Column(name = "규정타입", length = 10)
    private String ruleType;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;
}
