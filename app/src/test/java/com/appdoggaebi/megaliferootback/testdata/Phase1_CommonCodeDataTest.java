package com.appdoggaebi.megaliferootback.testdata;

import com.appdoggaebi.megaliferootback.common.domain.entity.CommonCode;
import com.appdoggaebi.megaliferootback.common.domain.entity.ProductCode;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

/**
 * Phase 1-1: 공용코드 & 상품코드 (기초 데이터)
 *
 * 삽입 순서: 1번째 (의존 없음 - 가장 먼저 실행)
 *
 * 공용코드: 시스템 전체에서 사용하는 드롭다운/코드값
 * 상품코드: 보험 상품 정보
 */
@SpringBootTest
@ActiveProfiles("test")
@Import(TestConfig.class)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class Phase1_CommonCodeDataTest {

    @Autowired
    private EntityManager em;

    @Test
    @Order(1)
    @Transactional
    @DisplayName("1-1. 공용코드 - 회사구분")
    void insertCommonCode_CompanyType() {
        // 대표코드: C0001 = 회사구분
        insertCommonCode("C0001", "00", "회사구분", "전체", null);
        insertCommonCode("C0001", "01", "회사구분", "메가라이프", "MLK");
        insertCommonCode("C0001", "02", "회사구분", "메가에셋", "MA");

        em.flush();
        System.out.println("[OK] 공용코드 - 회사구분 삽입 완료");
    }

    @Test
    @Order(2)
    @Transactional
    @DisplayName("1-2. 공용코드 - 채널구분")
    void insertCommonCode_Channel() {
        insertCommonCode("C0002", "00", "채널구분", "전체", null);
        insertCommonCode("C0002", "01", "채널구분", "GA", "GA채널");
        insertCommonCode("C0002", "02", "채널구분", "TM", "TM채널");

        em.flush();
        System.out.println("[OK] 공용코드 - 채널구분 삽입 완료");
    }

    @Test
    @Order(3)
    @Transactional
    @DisplayName("1-3. 공용코드 - 사원구분")
    void insertCommonCode_EmployeeType() {
        insertCommonCode("E0001", "00", "사원구분", "전체", null);
        insertCommonCode("E0001", "01", "사원구분", "정규직", null);
        insertCommonCode("E0001", "02", "사원구분", "계약직", null);
        insertCommonCode("E0001", "03", "사원구분", "FC", "설계사");
        insertCommonCode("E0001", "04", "사원구분", "도급직", null);

        em.flush();
        System.out.println("[OK] 공용코드 - 사원구분 삽입 완료");
    }

    @Test
    @Order(4)
    @Transactional
    @DisplayName("1-4. 공용코드 - 재직구분")
    void insertCommonCode_EmploymentType() {
        insertCommonCode("E0002", "00", "재직구분", "전체", null);
        insertCommonCode("E0002", "01", "재직구분", "재직", null);
        insertCommonCode("E0002", "02", "재직구분", "퇴직", null);
        insertCommonCode("E0002", "03", "재직구분", "휴직", null);

        em.flush();
        System.out.println("[OK] 공용코드 - 재직구분 삽입 완료");
    }

    @Test
    @Order(5)
    @Transactional
    @DisplayName("1-5. 공용코드 - 직위코드")
    void insertCommonCode_RankCode() {
        insertCommonCode("R0001", "01", "직위코드", "대표이사", null);
        insertCommonCode("R0001", "02", "직위코드", "상무", null);
        insertCommonCode("R0001", "03", "직위코드", "이사", null);
        insertCommonCode("R0001", "04", "직위코드", "부장", null);
        insertCommonCode("R0001", "05", "직위코드", "차장", null);
        insertCommonCode("R0001", "06", "직위코드", "과장", null);
        insertCommonCode("R0001", "07", "직위코드", "대리", null);
        insertCommonCode("R0001", "08", "직위코드", "주임", null);
        insertCommonCode("R0001", "09", "직위코드", "사원", null);
        insertCommonCode("R0001", "10", "직위코드", "FC", "설계사");

        em.flush();
        System.out.println("[OK] 공용코드 - 직위코드 삽입 완료");
    }

    @Test
    @Order(6)
    @Transactional
    @DisplayName("1-6. 공용코드 - 보험사코드")
    void insertCommonCode_InsuranceCompany() {
        insertCommonCode("I0001", "01", "보험사코드", "한화생명", "생보");
        insertCommonCode("I0001", "02", "보험사코드", "삼성생명", "생보");
        insertCommonCode("I0001", "03", "보험사코드", "교보생명", "생보");
        insertCommonCode("I0001", "04", "보험사코드", "미래에셋생명", "생보");
        insertCommonCode("I0001", "05", "보험사코드", "DB손해보험", "손보");
        insertCommonCode("I0001", "06", "보험사코드", "KB손해보험", "손보");
        insertCommonCode("I0001", "07", "보험사코드", "현대해상", "손보");
        insertCommonCode("I0001", "08", "보험사코드", "삼성화재", "손보");
        insertCommonCode("I0001", "09", "보험사코드", "메리츠화재", "손보");

        em.flush();
        System.out.println("[OK] 공용코드 - 보험사코드 삽입 완료");
    }

    @Test
    @Order(7)
    @Transactional
    @DisplayName("1-7. 공용코드 - 계약상태")
    void insertCommonCode_ContractStatus() {
        insertCommonCode("S0001", "01", "계약상태", "정상", null);
        insertCommonCode("S0001", "02", "계약상태", "실효", null);
        insertCommonCode("S0001", "03", "계약상태", "해지", null);
        insertCommonCode("S0001", "04", "계약상태", "만기", null);
        insertCommonCode("S0001", "05", "계약상태", "승인대기", null);
        insertCommonCode("S0001", "06", "계약상태", "반송", null);

        em.flush();
        System.out.println("[OK] 공용코드 - 계약상태 삽입 완료");
    }

    @Test
    @Order(8)
    @Transactional
    @DisplayName("1-8. 공용코드 - 납입주기")
    void insertCommonCode_PaymentCycle() {
        insertCommonCode("P0001", "01", "납입주기", "월납", null);
        insertCommonCode("P0001", "02", "납입주기", "3월납", null);
        insertCommonCode("P0001", "03", "납입주기", "6월납", null);
        insertCommonCode("P0001", "04", "납입주기", "연납", null);
        insertCommonCode("P0001", "05", "납입주기", "일시납", null);

        em.flush();
        System.out.println("[OK] 공용코드 - 납입주기 삽입 완료");
    }

    @Test
    @Order(9)
    @Transactional
    @DisplayName("1-9. 공용코드 - 점포구분/분류")
    void insertCommonCode_StoreType() {
        insertCommonCode("T0001", "01", "점포분류", "본부", null);
        insertCommonCode("T0001", "02", "점포분류", "사업단", null);
        insertCommonCode("T0001", "03", "점포분류", "지사", null);
        insertCommonCode("T0001", "04", "점포분류", "지점", null);
        insertCommonCode("T0001", "05", "점포분류", "팀", null);

        em.flush();
        System.out.println("[OK] 공용코드 - 점포분류 삽입 완료");
    }

    @Test
    @Order(10)
    @Transactional
    @DisplayName("1-10. 상품코드 - 한화생명 상품")
    void insertProductCode_HanwhaLife() {
        LocalDateTime now = LocalDateTime.now();

        em.persist(ProductCode.builder()
                .serialNumber(1)
                .partnerCompanyCode("01")  // 한화생명
                .productCode("L001")
                .partnerProductCode("HW-LIFE-001")
                .productType("생보")
                .productName("한화생명 종신보험")
                .representativeProductName("종신보험")
                .insuranceTypeCode("LI")
                .productMajorCategory("생명보험")
                .productMiddleCategory("종신보험")
                .productMinorCategory("일반종신")
                .commissionCategory("종신")
                .productAmount(100000000)
                .installment(240)
                .saleStartDate("20240101")
                .remarks("테스트 상품")
                .registrar("SYSTEM")
                .systemDate(now)
                .build());

        em.persist(ProductCode.builder()
                .serialNumber(2)
                .partnerCompanyCode("01")
                .productCode("L002")
                .partnerProductCode("HW-LIFE-002")
                .productType("생보")
                .productName("한화생명 연금보험")
                .representativeProductName("연금보험")
                .insuranceTypeCode("LI")
                .productMajorCategory("생명보험")
                .productMiddleCategory("연금보험")
                .productMinorCategory("일반연금")
                .commissionCategory("연금")
                .productAmount(50000000)
                .installment(120)
                .saleStartDate("20240101")
                .registrar("SYSTEM")
                .systemDate(now)
                .build());

        em.persist(ProductCode.builder()
                .serialNumber(3)
                .partnerCompanyCode("05")  // DB손해보험
                .productCode("N001")
                .partnerProductCode("DB-NL-001")
                .productType("손보")
                .productName("DB손해보험 자동차보험")
                .representativeProductName("자동차보험")
                .insuranceTypeCode("NL")
                .productMajorCategory("손해보험")
                .productMiddleCategory("자동차보험")
                .productMinorCategory("개인용")
                .commissionCategory("자동차")
                .productAmount(1200000)
                .installment(12)
                .saleStartDate("20240101")
                .registrar("SYSTEM")
                .systemDate(now)
                .build());

        em.persist(ProductCode.builder()
                .serialNumber(4)
                .partnerCompanyCode("07")  // 현대해상
                .productCode("N002")
                .partnerProductCode("HD-NL-001")
                .productType("손보")
                .productName("현대해상 실손보험")
                .representativeProductName("실손보험")
                .insuranceTypeCode("NL")
                .productMajorCategory("손해보험")
                .productMiddleCategory("건강보험")
                .productMinorCategory("실손의료비")
                .commissionCategory("실손")
                .productAmount(30000000)
                .installment(120)
                .saleStartDate("20240101")
                .registrar("SYSTEM")
                .systemDate(now)
                .build());

        em.flush();
        System.out.println("[OK] 상품코드 삽입 완료 (4건)");
    }

    // === Helper ===
    private void insertCommonCode(String repCode, String detCode, String repName, String detName, String category1) {
        em.persist(CommonCode.builder()
                .representativeCode(repCode)
                .detailCode(detCode)
                .representativeName(repName)
                .detailName(detName)
                .category1(category1)
                .gaUsageType("Y")
                .registrar("SYSTEM")
                .systemDate(LocalDateTime.now())
                .build());
    }
}
