package com.appdoggaebi.megaliferootback.testdata;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionConversionRule;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayHanwhaLife;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Phase 2-2: 수수료 데이터
 *
 * 삽입 순서: 6번째 (계약 다음)
 *
 * 수수료환산규정: 보험사/상품별 환산율
 * 수수료적립: FC별 수수료 적립 내역
 * Pay_한화생명: 한화생명 수수료 지급 상세
 */
@SpringBootTest
@ActiveProfiles("test")
@Import(TestConfig.class)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class Phase2_CommissionDataTest {

    @Autowired
    private EntityManager em;

    private static final LocalDateTime NOW = LocalDateTime.now();

    @Test
    @Order(1)
    @Transactional
    @DisplayName("6-1. 수수료환산규정 - 한화생명")
    void insertCommissionConversionRule() {
        // 한화생명 종신보험 월납 환산규정
        em.persist(CommissionConversionRule.builder()
                .headquartersCode("S100000000")
                .branchCode("S111000000")
                .subBranchCode("S111100000")
                .insuranceCompanyCode("01")
                .insuranceCompanyType("생보")
                .productType("종신")
                .productCode("L001")
                .productName("한화생명 종신보험")
                .paymentStart(1)
                .paymentEnd(240)
                .paymentCycle("월납")
                .paymentBasis("보험료")
                .startDate("20240101")
                .endDate("99991231")
                .seq(1)
                .adjustmentRate(new BigDecimal("1.000"))
                .endType("N")
                .registrar("SYSTEM")
                .systemDate(NOW)
                .build());

        // 한화생명 연금보험 월납 환산규정
        em.persist(CommissionConversionRule.builder()
                .headquartersCode("S100000000")
                .branchCode("S111000000")
                .subBranchCode("S111100000")
                .insuranceCompanyCode("01")
                .insuranceCompanyType("생보")
                .productType("연금")
                .productCode("L002")
                .productName("한화생명 연금보험")
                .paymentStart(1)
                .paymentEnd(120)
                .paymentCycle("월납")
                .paymentBasis("보험료")
                .startDate("20240101")
                .endDate("99991231")
                .seq(1)
                .adjustmentRate(new BigDecimal("1.200"))
                .endType("N")
                .registrar("SYSTEM")
                .systemDate(NOW)
                .build());

        // DB손해보험 자동차보험 환산규정
        em.persist(CommissionConversionRule.builder()
                .headquartersCode("S100000000")
                .branchCode("S111000000")
                .subBranchCode("S111100000")
                .insuranceCompanyCode("05")
                .insuranceCompanyType("손보")
                .productType("자동차")
                .productCode("N001")
                .productName("DB손해보험 자동차보험")
                .paymentStart(1)
                .paymentEnd(12)
                .paymentCycle("월납")
                .paymentBasis("보험료")
                .startDate("20240101")
                .endDate("99991231")
                .seq(1)
                .adjustmentRate(new BigDecimal("0.800"))
                .endType("N")
                .registrar("SYSTEM")
                .systemDate(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 수수료환산규정 삽입 완료 (3건)");
    }

    @Test
    @Order(2)
    @Transactional
    @DisplayName("6-2. 수수료적립 - FC별 적립 내역")
    void insertCommissionAccumulation() {
        // FC0001 - 2025년 10~12월 수수료 적립
        String[] months = {"2025-10-01", "2025-11-01", "2025-12-01"};
        int[] amounts = {480000, 480000, 480000};

        for (int i = 0; i < months.length; i++) {
            em.persist(CommissionAccumulation.builder()
                    .accumulationDate(months[i])
                    .employeeCode("FC0001")
                    .accumulationType("일반")
                    .headquartersCode("S100000000")
                    .preTaxTotalPayment(amounts[i])
                    .accumulationTargetAmount((int)(amounts[i] * 0.1))  // 10% 적립
                    .amount((int)(amounts[i] * 0.1))
                    .registrar("SYSTEM")
                    .systemDate(NOW)
                    .build());
        }

        // FC0002 - 2025년 11~12월 수수료 적립
        String[] months2 = {"2025-11-01", "2025-12-01"};
        int[] amounts2 = {600000, 600000};

        for (int i = 0; i < months2.length; i++) {
            em.persist(CommissionAccumulation.builder()
                    .accumulationDate(months2[i])
                    .employeeCode("FC0002")
                    .accumulationType("일반")
                    .headquartersCode("S100000000")
                    .preTaxTotalPayment(amounts2[i])
                    .accumulationTargetAmount((int)(amounts2[i] * 0.1))
                    .amount((int)(amounts2[i] * 0.1))
                    .registrar("SYSTEM")
                    .systemDate(NOW)
                    .build());
        }

        em.flush();
        System.out.println("[OK] 수수료적립 삽입 완료 (5건)");
    }

    @Test
    @Order(3)
    @Transactional
    @DisplayName("6-3. Pay_한화생명 - 수수료 지급 상세")
    void insertPayHanwhaLife() {
        // FC0001 종신보험 수수료 (2025년 10~12월)
        for (int month = 10; month <= 12; month++) {
            String perfMonth = String.format("2025%02d", month);
            em.persist(PayHanwhaLife.builder()
                    .performanceMonth(perfMonth)
                    .policyNumber("HW-2024-00001")
                    .contractCode("HW-AG-0001")
                    .serialNumber((long) month)
                    .status("정상")
                    .category("생보")
                    .detailType("1차년도모집")
                    .paymentInstallment(12 + month)
                    //.installment removed - field not in entity
                    .firstPaymentType("계속")
                    .organizationName("강남1지사 > 역삼지점 > 역삼1팀")
                    .recruitEmployee("정설계")
                    .collectionEmployee("정설계")
                    .contractDate("20240115")
                    .contractorName("김고객")
                    .paymentMethod("이체")
                    .productName("한화생명 종신보험")
                    .insuranceType("종신")
                    .premium(200000L)
                    .convertedPremium(200000L)
                    .firstYearRecruitment(240000L)       // 모집수수료
                    .customerManagement(48000L)           // 고객관리수수료
                    .total(288000L)
                    .registrar("SYSTEM")
                    .systemDate(NOW)
                    .build());
        }

        // FC0002 연금보험 수수료 (2025년 11~12월)
        for (int month = 11; month <= 12; month++) {
            String perfMonth = String.format("2025%02d", month);
            em.persist(PayHanwhaLife.builder()
                    .performanceMonth(perfMonth)
                    .policyNumber("HW-2024-00002")
                    .contractCode("HW-AG-0002")
                    .serialNumber((long) month)
                    .status("정상")
                    .category("생보")
                    .detailType("1차년도모집")
                    .paymentInstallment(8 + month)
                    //.installment removed - field not in entity
                    .firstPaymentType("계속")
                    .organizationName("강남1지사 > 역삼지점 > 역삼1팀")
                    .recruitEmployee("한설계")
                    .collectionEmployee("한설계")
                    .contractDate("20240220")
                    .contractorName("이고객")
                    .paymentMethod("이체")
                    .productName("한화생명 연금보험")
                    .insuranceType("연금")
                    .premium(300000L)
                    .convertedPremium(360000L)  // 환산율 1.2배
                    .firstYearRecruitment(360000L)
                    .customerManagement(72000L)
                    .total(432000L)
                    .registrar("SYSTEM")
                    .systemDate(NOW)
                    .build());
        }

        em.flush();
        System.out.println("[OK] Pay_한화생명 삽입 완료 (5건)");
    }
}
