package com.appdoggaebi.megaliferootback.testdata;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractStatusHistory;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

/**
 * Phase 2-1: 계약 데이터
 *
 * 삽입 순서: 5번째 (사원/조직/상품 다음)
 *
 * 계약마스터: 보험 계약 정보 (모집FC, 관리FC, 계약자, 피보험자 등)
 * 계약상태이력: 계약 상태 변경 기록
 * 수납정보: 보험료 수납 내역
 */
@SpringBootTest
@ActiveProfiles("test")
@Import(TestConfig.class)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class Phase2_ContractDataTest {

    @Autowired
    private EntityManager em;

    private static final LocalDateTime NOW = LocalDateTime.now();

    @Test
    @Order(1)
    @Transactional
    @DisplayName("5-1. 계약마스터 - 한화생명 종신보험")
    void insertContract_HanwhaLifeWholeLife() {
        em.persist(ContractMaster.builder()
                .insuranceCompanyCode("01")  // 한화생명
                .policyNumber("HW-2024-00001")
                .contractDate("20240115")
                .insuranceStartDate("20240201")
                .insuranceEndDate("99991231")
                .contractType("신규")
                .insuranceTypeCode("LI")
                .productCode("L001")
                .productName("한화생명 종신보험")
                .paymentCycle("월납")
                .paymentDueCode("20")
                .paymentDueName("20년납")
                .paymentPeriodType("Y")
                .insurancePeriod("종신")
                .insurancePeriodType("W")
                .insuranceAmount(100000000L)
                .firstPremium(200000L)
                .originalPremium(200000L)
                .actualPremium(200000L)
                .monthlyPremium(200000L)
                .monthlyConvertedPremium(200000L)
                .insurerConvertedP1stYear(2400000L)
                .convertedP1stYear(2400000L)
                .mc1stYear(2400000L)
                .totalConvertedPremium(2400000L)
                .contractStatus("정상")
                .contractStatusInsurer("정상유지")
                .Status("완납")
                .lastPaymentInstallment(24L)
                .lastPaymentDate("20260101")
                .lastPaymentMonth("202601")
                .upcomingInstallment(25)
                // 모집 FC
                .recruitAgentCode("HW-AG-0001")
                .recruitEmployeeCode("FC0001")
                // 관리 FC
                .managerAgentCode("HW-AG-0001")
                .managerEmployeeCode("FC0001")
                // 수금 FC
                .collectionAgentCode("HW-AG-0001")
                .collectionEmployeeCode("FC0001")
                // 계약자
                .contractorName("김고객")
                .contractorType("1")  // 개인
                .contractorResidentNumber("900101-1")
                .contractorMobile("010-1234-5678")
                .contractorEmail("customer1@test.com")
                .contractorZipCode("06234")
                .contractorAddress1("서울특별시 강남구 역삼동")
                .contractorAddress2("123-45")
                .contractorJob("회사원")
                // 피보험자 (본인)
                .insuredName("김고객")
                .insuredType("1")
                .insuredResidentNumber("900101-1")
                .insuredMobile("010-1234-5678")
                .contractorRelation("본인")
                // 계좌
                .bankName("국민은행")
                .accountNumber("123-456-789012")
                .accountHolder("김고객")
                .renewalYn("N")
                .prepaymentYn("N")
                .registerEmployeeCode("FC0001")
                .registerDate(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 계약마스터 - 한화생명 종신보험 삽입 완료");
    }

    @Test
    @Order(2)
    @Transactional
    @DisplayName("5-2. 계약마스터 - 한화생명 연금보험")
    void insertContract_HanwhaLifePension() {
        em.persist(ContractMaster.builder()
                .insuranceCompanyCode("01")
                .policyNumber("HW-2024-00002")
                .contractDate("20240220")
                .insuranceStartDate("20240301")
                .insuranceEndDate("20540301")
                .contractType("신규")
                .insuranceTypeCode("LI")
                .productCode("L002")
                .productName("한화생명 연금보험")
                .paymentCycle("월납")
                .paymentDueCode("10")
                .paymentDueName("10년납")
                .paymentPeriodType("Y")
                .insurancePeriod("30")
                .insurancePeriodType("Y")
                .pensionStartAge(65)
                .insuranceAmount(50000000L)
                .firstPremium(300000L)
                .originalPremium(300000L)
                .actualPremium(300000L)
                .monthlyPremium(300000L)
                .monthlyConvertedPremium(300000L)
                .convertedP1stYear(3600000L)
                .totalConvertedPremium(3600000L)
                .contractStatus("정상")
                .contractStatusInsurer("정상유지")
                .Status("완납")
                .lastPaymentInstallment(22L)
                .lastPaymentDate("20251201")
                .lastPaymentMonth("202512")
                .upcomingInstallment(23)
                .recruitAgentCode("HW-AG-0002")
                .recruitEmployeeCode("FC0002")
                .managerAgentCode("HW-AG-0002")
                .managerEmployeeCode("FC0002")
                .collectionAgentCode("HW-AG-0002")
                .collectionEmployeeCode("FC0002")
                .contractorName("이고객")
                .contractorType("1")
                .contractorResidentNumber("920315-2")
                .contractorMobile("010-2222-3333")
                .contractorEmail("customer2@test.com")
                .contractorJob("자영업")
                .insuredName("이고객")
                .insuredType("1")
                .insuredResidentNumber("920315-2")
                .contractorRelation("본인")
                .bankName("신한은행")
                .accountNumber("110-123-456789")
                .accountHolder("이고객")
                .renewalYn("N")
                .prepaymentYn("N")
                .registerEmployeeCode("FC0002")
                .registerDate(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 계약마스터 - 한화생명 연금보험 삽입 완료");
    }

    @Test
    @Order(3)
    @Transactional
    @DisplayName("5-3. 계약마스터 - DB손해보험 자동차보험 + 실효계약")
    void insertContract_NonLife() {
        // DB손해보험 자동차보험
        em.persist(ContractMaster.builder()
                .insuranceCompanyCode("05")
                .policyNumber("DB-2024-00001")
                .contractDate("20240301")
                .insuranceStartDate("20240310")
                .insuranceEndDate("20250310")
                .contractType("신규")
                .insuranceTypeCode("NL")
                .productCode("N001")
                .productName("DB손해보험 자동차보험")
                .paymentCycle("월납")
                .paymentDueCode("01")
                .paymentDueName("1년납")
                .paymentPeriodType("Y")
                .insurancePeriod("1")
                .insurancePeriodType("Y")
                .insuranceAmount(1200000L)
                .firstPremium(100000L)
                .originalPremium(100000L)
                .actualPremium(100000L)
                .monthlyPremium(100000L)
                .monthlyConvertedPremium(100000L)
                .convertedP1stYear(1200000L)
                .totalConvertedPremium(1200000L)
                .contractStatus("정상")
                .Status("완납")
                .lastPaymentInstallment(12L)
                .lastPaymentDate("20250201")
                .recruitAgentCode("DB-AG-0001")
                .recruitEmployeeCode("FC0001")
                .managerEmployeeCode("FC0001")
                .contractorName("박고객")
                .contractorType("1")
                .contractorMobile("010-4444-5555")
                .vehicleNumber("12가3456")
                .insuredName("박고객")
                .insuredType("1")
                .contractorRelation("본인")
                .renewalYn("N")
                .registerEmployeeCode("FC0001")
                .registerDate(NOW)
                .build());

        // 실효 계약 (해지)
        em.persist(ContractMaster.builder()
                .insuranceCompanyCode("07")
                .policyNumber("HD-2023-00001")
                .contractDate("20230601")
                .insuranceStartDate("20230701")
                .insuranceEndDate("20530701")
                .contractType("신규")
                .insuranceTypeCode("NL")
                .productCode("N002")
                .productName("현대해상 실손보험")
                .paymentCycle("월납")
                .paymentDueCode("30")
                .paymentDueName("30년납")
                .paymentPeriodType("Y")
                .insurancePeriod("30")
                .insurancePeriodType("Y")
                .insuranceAmount(30000000L)
                .firstPremium(50000L)
                .originalPremium(50000L)
                .actualPremium(50000L)
                .monthlyPremium(50000L)
                .monthlyConvertedPremium(50000L)
                .convertedP1stYear(600000L)
                .totalConvertedPremium(600000L)
                .contractStatus("해지")
                .contractStatusInsurer("해지")
                .Status("미납")
                .lastPaymentInstallment(6L)
                .lastPaymentDate("20231201")
                .recruitAgentCode("HD-AG-0002")
                .recruitEmployeeCode("FC0002")
                .managerEmployeeCode("FC0002")
                .contractorName("최고객")
                .contractorType("1")
                .contractorMobile("010-6666-7777")
                .insuredName("최고객")
                .insuredType("1")
                .contractorRelation("본인")
                .renewalYn("N")
                .registerEmployeeCode("FC0002")
                .registerDate(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 계약마스터 - 손보/실효 삽입 완료 (2건)");
    }

    @Test
    @Order(4)
    @Transactional
    @DisplayName("5-4. 계약상태이력")
    void insertContractStatusHistory() {
        // HW-2024-00001 정상 이력
        em.persist(ContractStatusHistory.builder()
                .insuranceCompanyCode("01")
                .policyNumber("HW-2024-00001")
                .serialNumber(1L)
                .startDate("20240201")
                .contractStatus("정상")
                .contractStatusInsurer("정상유지")
                .changeType("신규체결")
                .installment(1)
                .paidPremium(200000L)
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // HD-2023-00001 정상 → 해지 이력
        em.persist(ContractStatusHistory.builder()
                .insuranceCompanyCode("07")
                .policyNumber("HD-2023-00001")
                .serialNumber(1L)
                .startDate("20230701")
                .endDate("20240101")
                .contractStatus("정상")
                .contractStatusInsurer("정상유지")
                .changeType("신규체결")
                .installment(1)
                .paidPremium(50000L)
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        em.persist(ContractStatusHistory.builder()
                .insuranceCompanyCode("07")
                .policyNumber("HD-2023-00001")
                .serialNumber(2L)
                .startDate("20240101")
                .contractStatus("해지")
                .contractStatusInsurer("해지")
                .changeType("미납해지")
                .installment(6)
                .remarks("3회 이상 미납으로 자동해지")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 계약상태이력 삽입 완료 (3건)");
    }

    @Test
    @Order(5)
    @Transactional
    @DisplayName("5-5. 수납정보")
    void insertCollectionInfo() {
        // HW-2024-00001 수납 이력 (최근 3개월)
        for (int i = 0; i < 3; i++) {
            String month = String.format("2025%02d", 10 + i);  // 202510, 202511, 202512
            String date = month + "01";
            em.persist(CollectionInfo.builder()
                    .collectionDate(date)
                    .employeeCode("FC0001")
                    .insuranceCompany("01")
                    .policyNumber("HW-2024-00001")
                    .collectionNumber(22 + i)
                    .paymentInstallment(22 + i)
                    .paymentMonth(month)
                    .paymentDate(date)
                    .premium(200000L)
                    .productName("한화생명 종신보험")
                    .contractor("김고객")
                    .agentCode("HW-AG-0001")
                    .agentName("정설계")
                    .contractDate("20240115")
                    .paymentCycle("월납")
                    .collectionStatus("정상")
                    .category("생보")
                    .collectionEmployeeCode("FC0001")
                    .recruitEmployeeCode("FC0001")
                    .collectionRegisterDate(NOW)
                    .build());
        }

        // HW-2024-00002 수납 이력
        for (int i = 0; i < 2; i++) {
            String month = String.format("2025%02d", 11 + i);  // 202511, 202512
            String date = month + "01";
            em.persist(CollectionInfo.builder()
                    .collectionDate(date)
                    .employeeCode("FC0002")
                    .insuranceCompany("01")
                    .policyNumber("HW-2024-00002")
                    .collectionNumber(20 + i)
                    .paymentInstallment(20 + i)
                    .paymentMonth(month)
                    .paymentDate(date)
                    .premium(300000L)
                    .productName("한화생명 연금보험")
                    .contractor("이고객")
                    .agentCode("HW-AG-0002")
                    .agentName("한설계")
                    .contractDate("20240220")
                    .paymentCycle("월납")
                    .collectionStatus("정상")
                    .category("생보")
                    .collectionEmployeeCode("FC0002")
                    .recruitEmployeeCode("FC0002")
                    .collectionRegisterDate(NOW)
                    .build());
        }

        em.flush();
        System.out.println("[OK] 수납정보 삽입 완료 (5건)");
    }
}
