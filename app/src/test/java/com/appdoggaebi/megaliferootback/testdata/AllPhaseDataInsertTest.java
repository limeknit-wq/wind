package com.appdoggaebi.megaliferootback.testdata;

import com.appdoggaebi.megaliferootback.common.domain.entity.CommonCode;
import com.appdoggaebi.megaliferootback.common.domain.entity.ProductCode;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionConversionRule;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayHanwhaLife;
import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractStatusHistory;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeUserInfo;
import com.appdoggaebi.megaliferootback.hr.domain.entity.OgDeptMst;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyAUTHGROUPPGM;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyMenuMst;
import com.appdoggaebi.megaliferootback.system.domain.entity.SySYSUSER;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.annotation.Commit;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 전체 Phase 데이터를 한번에 삽입하는 통합 테스트
 *
 * === 데이터 삽입 순서 (의존관계 순) ===
 *
 * Phase 1: 기초 데이터 (시스템관리 + 인사조직 + 로그인)
 *   Step 1. 공용코드 (CommonCode)           → 의존 없음
 *   Step 2. 상품코드 (ProductCode)           → 의존 없음
 *   Step 3. 조직마스터 (OG_DEPT_MST)         → 상위 조직 먼저
 *   Step 4. 점포마스터 (점포마스터)            → 상위 점포 먼저
 *   Step 5. 사원 (사원마스터$$)               → 조직/점포 필요
 *   Step 6. 사원_사용인코드                    → 사원 필요
 *   Step 7. 메뉴마스터 (SY_MENU_MST)         → 상위 메뉴 먼저
 *   Step 8. 권한그룹 (SY_AUTHGROUPPGM)       → 메뉴 필요
 *   Step 9. 시스템사용자 (SY_SYSUSER$$)       → 사원 + 권한 필요
 *
 * Phase 2: 핵심 업무 (계약관리 + 수수료)
 *   Step 10. 계약마스터 (계약마스터)            → 사원/보험사/상품 필요
 *   Step 11. 계약상태이력 (계약상태이력)         → 계약 필요
 *   Step 12. 수납정보 (수납정보_사업단)          → 계약/사원 필요
 *   Step 13. 수수료환산규정 (수수료환산규정)      → 조직/보험사 필요
 *   Step 14. 수수료적립 (수수료적립)            → 사원 필요
 *   Step 15. Pay_한화생명                     → 계약/수수료규정 필요
 *
 * 실행 방법:
 *   ./gradlew :app:test --tests "*.AllPhaseDataInsertTest" -Dspring.profiles.active=test
 *
 * 주의: 실제 beta DB에 데이터를 넣으므로 신중하게 실행하세요.
 *       @Transactional이 걸려있어 테스트 후 롤백됩니다.
 *       실제 DB에 커밋하려면 @Transactional을 제거하거나 @Commit을 추가하세요.
 */
@SpringBootTest
@ActiveProfiles("test")
@Import(TestConfig.class)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class AllPhaseDataInsertTest {

    @Autowired
    private EntityManager em;

    private static final LocalDateTime NOW = LocalDateTime.now();

    // =============================================
    // Phase 1: 기초 데이터
    // =============================================

    @Test
    @Order(1)
    @Transactional
    @Commit
    @DisplayName("Phase1 Step1~2: 공용코드 + 상품코드")
    void step1_CommonAndProduct() {
        // === 공용코드 ===
        // 회사구분
        cc("C0001", "01", "회사구분", "메가라이프", "MLK");
        cc("C0001", "02", "회사구분", "메가에셋", "MA");
        // 채널
        cc("C0002", "01", "채널구분", "GA", "GA채널");
        cc("C0002", "02", "채널구분", "TM", "TM채널");
        // 사원구분
        cc("E0001", "01", "사원구분", "정규직", null);
        cc("E0001", "02", "사원구분", "계약직", null);
        cc("E0001", "03", "사원구분", "FC", "설계사");
        // 재직구분
        cc("E0002", "01", "재직구분", "재직", null);
        cc("E0002", "02", "재직구분", "퇴직", null);
        cc("E0002", "03", "재직구분", "휴직", null);
        // 직위코드
        cc("R0001", "01", "직위코드", "대표이사", null);
        cc("R0001", "03", "직위코드", "이사", null);
        cc("R0001", "04", "직위코드", "부장", null);
        cc("R0001", "10", "직위코드", "FC", null);
        // 보험사
        cc("I0001", "01", "보험사코드", "한화생명", "생보");
        cc("I0001", "05", "보험사코드", "DB손해보험", "손보");
        cc("I0001", "07", "보험사코드", "현대해상", "손보");
        // 계약상태
        cc("S0001", "01", "계약상태", "정상", null);
        cc("S0001", "02", "계약상태", "실효", null);
        cc("S0001", "03", "계약상태", "해지", null);
        cc("S0001", "04", "계약상태", "만기", null);
        // 납입주기
        cc("P0001", "01", "납입주기", "월납", null);
        cc("P0001", "04", "납입주기", "연납", null);
        cc("P0001", "05", "납입주기", "일시납", null);
        // 점포분류
        cc("T0001", "02", "점포분류", "본부", null);
        cc("T0001", "03", "점포분류", "사업단", null);
        cc("T0001", "04", "점포분류", "지사", null);
        cc("T0001", "05", "점포분류", "지점", null);
        cc("T0001", "06", "점포분류", "팀", null);

        // === 상품코드 ===
        em.persist(ProductCode.builder()
                .serialNumber(1).partnerCompanyCode("01").productCode("L001")
                .partnerProductCode("HW-LIFE-001").productType("생보")
                .productName("한화생명 종신보험").representativeProductName("종신보험")
                .insuranceTypeCode("LI").productMajorCategory("생명보험")
                .productMiddleCategory("종신보험").commissionCategory("종신")
                .productAmount(100000000).installment(240)
                .saleStartDate("20240101").registrar("SYSTEM").systemDate(NOW).build());

        em.persist(ProductCode.builder()
                .serialNumber(2).partnerCompanyCode("01").productCode("L002")
                .partnerProductCode("HW-LIFE-002").productType("생보")
                .productName("한화생명 연금보험").representativeProductName("연금보험")
                .insuranceTypeCode("LI").productMajorCategory("생명보험")
                .productMiddleCategory("연금보험").commissionCategory("연금")
                .productAmount(50000000).installment(120)
                .saleStartDate("20240101").registrar("SYSTEM").systemDate(NOW).build());

        em.persist(ProductCode.builder()
                .serialNumber(3).partnerCompanyCode("05").productCode("N001")
                .partnerProductCode("DB-NL-001").productType("손보")
                .productName("DB손해보험 자동차보험").representativeProductName("자동차보험")
                .insuranceTypeCode("NL").productMajorCategory("손해보험")
                .productMiddleCategory("자동차보험").commissionCategory("자동차")
                .productAmount(1200000).installment(12)
                .saleStartDate("20240101").registrar("SYSTEM").systemDate(NOW).build());

        em.flush();
        System.out.println("[Phase1 Step1~2 완료] 공용코드 28건 + 상품코드 3건");
    }

    @Test
    @Order(2)
    @Transactional
    @Commit
    @DisplayName("Phase1 Step3~4: 조직 + 점포")
    void step2_OrgAndStore() {
        // === 조직 (회사>채널>본부>사업단>지사>지점>팀) ===
        org("0000000001", "메가라이프", "00", "0", 0, "01", null, null, "0000000001", null, null, null, null, null, null);
        org("0000000010", "GA채널", "01", "1", 1, "01", "0000000010", null, "0000000001", "0000000010", null, null, null, null, null);
        org("1000000000", "제1본부", "02", "2", 2, "01", "0000000010", "1000000000", "0000000001", "0000000010", "1000000000", null, null, null, null);
        org("1100000000", "강남사업단", "03", "3", 3, "01", "0000000010", "1000000000", "0000000001", "0000000010", "1000000000", "1100000000", null, null, null);
        org("1110000000", "강남1지사", "04", "4", 4, "01", "0000000010", "1000000000", "0000000001", "0000000010", "1000000000", "1100000000", "1110000000", null, null);
        org("1111000000", "역삼지점", "05", "5", 5, "01", "0000000010", "1000000000", "0000000001", "0000000010", "1000000000", "1100000000", "1110000000", "1111000000", null);
        org("1111100000", "역삼1팀", "06", "6", 6, "01", "0000000010", "1000000000", "0000000001", "0000000010", "1000000000", "1100000000", "1110000000", "1111000000", "1111100000");

        // === 점포 (본부~팀) ===
        em.persist(StoreMaster.builder().storeCode("S100000000").storeName("제1본부").storeClassification("02")
                .useYn("Y").companyCode("01").channel("01").headquartersCode("S100000000")
                .openDate("20200101").registerEmployeeCode("SYSTEM").registerDate(NOW).build());

        em.persist(StoreMaster.builder().storeCode("S110000000").storeName("강남사업단").storeClassification("03")
                .directStoreCode("S100000000").useYn("Y").companyCode("01").channel("01")
                .headquartersCode("S100000000").businessUnitCode("S110000000")
                .openDate("20200101").registerEmployeeCode("SYSTEM").registerDate(NOW).build());

        em.persist(StoreMaster.builder().storeCode("S111000000").storeName("강남1지사").storeClassification("04")
                .directStoreCode("S110000000").useYn("Y").companyCode("01").channel("01")
                .headquartersCode("S100000000").businessUnitCode("S110000000").branchCode("S111000000")
                .commission("Y").incomeSettlementTarget("Y").branchCodeGrade("A")
                .openDate("20200101").registerEmployeeCode("SYSTEM").registerDate(NOW).build());

        em.persist(StoreMaster.builder().storeCode("S111100000").storeName("역삼지점").storeClassification("05")
                .directStoreCode("S111000000").useYn("Y").companyCode("01").channel("01")
                .headquartersCode("S100000000").businessUnitCode("S110000000")
                .branchCode("S111000000").subBranchCode("S111100000")
                .openDate("20200101").registerEmployeeCode("SYSTEM").registerDate(NOW).build());

        em.persist(StoreMaster.builder().storeCode("S111110000").storeName("역삼1팀").storeClassification("06")
                .directStoreCode("S111100000").useYn("Y").companyCode("01").channel("01")
                .headquartersCode("S100000000").businessUnitCode("S110000000")
                .branchCode("S111000000").subBranchCode("S111100000").teamCode("S111110000")
                .openDate("20200101").registerEmployeeCode("SYSTEM").registerDate(NOW).build());

        em.flush();
        System.out.println("[Phase1 Step3~4 완료] 조직 7건 + 점포 5건");
    }

    @Test
    @Order(3)
    @Transactional
    @Commit
    @DisplayName("Phase1 Step5~6: 사원 + 사용인코드")
    void step3_Employee() {
        // 관리자
        emp("ADM001", "김대표", "남", "19700101", "20200101", "01", "01", "01", "S100000000", "S100000000",
                null, null, null, null, "admin@megalife.co.kr", "01012345678", "N", "Y", "N");
        // 본부장
        emp("MGR001", "이본부장", "남", "19750315", "20200301", "01", "01", "03", "S100000000", "S100000000",
                "S110000000", null, null, null, "mgr@megalife.co.kr", "01098765432", "N", "Y", "N");
        // 지사장
        emp("BRM001", "박지사장", "남", "19800520", "20210101", "01", "01", "04", "S111000000", "S100000000",
                "S110000000", "S111000000", null, null, "branch@megalife.co.kr", "01011112222", "N", "Y", "Y");
        // 팀장
        emp("TML001", "최팀장", "여", "19850915", "20210601", "03", "01", "10", "S111110000", "S100000000",
                "S110000000", "S111000000", "S111100000", "S111110000", "team@megalife.co.kr", "01033334444", "N", "Y", "Y");
        // FC 1
        emp("FC0001", "정설계", "남", "19900101", "20220101", "03", "01", "10", "S111110000", "S100000000",
                "S110000000", "S111000000", "S111100000", "S111110000", "fc001@megalife.co.kr", "01055556666", "N", "Y", "Y");
        // FC 2
        emp("FC0002", "한설계", "여", "19920315", "20220601", "03", "01", "10", "S111110000", "S100000000",
                "S110000000", "S111000000", "S111100000", "S111110000", "fc002@megalife.co.kr", "01077778888", "N", "Y", "Y");
        // FC 3 (퇴직)
        em.persist(Employee.builder().employeeCode("FC0003").employeeName("강퇴직").gender("남")
                .actualBirthday("19880720").joinDate("20210101").resignDate("20250630").dismissalDate("20250630")
                .employeeType("03").employmentType("02").rankCode("10").storeCode("S111100000")
                .companyCode("01").channel("01").headquartersCode("S100000000").businessUnitCode("S110000000")
                .branchCode("S111000000").subBranchCode("S111100000")
                .resignedYn("Y").foreignerYn("N").activeYn("N").settlementTarget("N").commissionTargetYn("N")
                .logicalDeleteYn("N").registerEmployeeCode("SYSTEM").registerDate(NOW).build());

        // === 사용인코드 ===
        agent("01", "HW-AG-0001", 1L, "20220101", "FC0001");
        agent("05", "DB-AG-0001", 1L, "20220101", "FC0001");
        agent("01", "HW-AG-0002", 1L, "20220601", "FC0002");
        agent("07", "HD-AG-0002", 1L, "20220601", "FC0002");

        em.flush();
        System.out.println("[Phase1 Step5~6 완료] 사원 7건 + 사용인코드 4건");
    }

    @Test
    @Order(4)
    @Transactional
    @Commit
    @DisplayName("Phase1 Step7~9: 메뉴 + 권한 + 로그인사용자")
    void step4_SystemSetup() {
        // === 메뉴 ===
        menu("ROOT", "메가라이프", null, 0L, "MENU", 1L);
        menu("M_HR", "인사조직", "ROOT", 1L, "MENU", 1L);
        menu("M_CONTRACT", "계약관리", "ROOT", 1L, "MENU", 2L);
        menu("M_COMM", "수수료", "ROOT", 1L, "MENU", 3L);
        menu("M_SYSTEM", "시스템관리", "ROOT", 1L, "MENU", 8L);
        menu("M_MYPAGE", "My메가", "ROOT", 1L, "MENU", 10L);
        // 하위 메뉴
        menu("HR_EMP", "사원관리", "M_HR", 2L, "PAGE", 1L);
        menu("HR_ORG", "조직관리", "M_HR", 2L, "PAGE", 2L);
        menu("CT_LIST", "계약조회", "M_CONTRACT", 2L, "PAGE", 1L);
        menu("CT_COLLECT", "수납관리", "M_CONTRACT", 2L, "PAGE", 2L);
        menu("CM_SUMMARY", "수수료총괄", "M_COMM", 2L, "PAGE", 1L);
        menu("CM_PAY", "수수료지급", "M_COMM", 2L, "PAGE", 2L);
        menu("SY_MENU", "메뉴관리", "M_SYSTEM", 2L, "PAGE", 1L);
        menu("SY_AUTH", "권한관리", "M_SYSTEM", 2L, "PAGE", 2L);

        // === 권한 ===
        String[] allMenus = {"ROOT", "M_HR", "M_CONTRACT", "M_COMM", "M_SYSTEM", "M_MYPAGE",
                "HR_EMP", "HR_ORG", "CT_LIST", "CT_COLLECT", "CM_SUMMARY", "CM_PAY", "SY_MENU", "SY_AUTH"};
        for (String m : allMenus) auth("ADMIN", m, "Y", "Y");

        String[] branchMenus = {"ROOT", "M_HR", "M_CONTRACT", "M_COMM", "M_MYPAGE",
                "HR_EMP", "HR_ORG", "CT_LIST", "CT_COLLECT", "CM_SUMMARY", "CM_PAY"};
        for (String m : branchMenus) auth("BRANCH", m, "Y", "Y");

        String[] fcMenus = {"ROOT", "M_CONTRACT", "M_COMM", "M_MYPAGE", "CT_LIST", "CM_SUMMARY"};
        for (String m : fcMenus) auth("FC", m, "Y", "N");

        // === 시스템사용자 ===
        sysUser("admin", "ADM001", "Y", "ADMIN", 1L);
        sysUser("branch01", "BRM001", "N", "BRANCH", 2L);
        sysUser("team01", "TML001", "N", "BRANCH", 3L);
        sysUser("fc0001", "FC0001", "N", "FC", 4L);
        sysUser("fc0002", "FC0002", "N", "FC", 5L);

        em.flush();
        System.out.println("[Phase1 Step7~9 완료] 메뉴 14건 + 권한 31건 + 사용자 5건");
    }

    // =============================================
    // Phase 2: 핵심 업무
    // =============================================

    @Test
    @Order(5)
    @Transactional
    @Commit
    @DisplayName("Phase2 Step10~12: 계약 + 상태이력 + 수납")
    void step5_Contract() {
        // FK 제약조건 해제 (계약마스터 → 사원마스터 등 참조, 각 테스트 독립 실행)
        em.createNativeQuery("SET FOREIGN_KEY_CHECKS=0").executeUpdate();

        // === 계약마스터 ===
        // 한화생명 종신보험 (정상)
        em.persist(ContractMaster.builder()
                .contractCode(90001)
                .insuranceCompanyCode("01").policyNumber("HW-2024-00001")
                .contractDate("20240115").insuranceStartDate("20240201")
                .contractType("신규").insuranceTypeCode("LI").productCode("L001")
                .productName("한화생명 종신보험").paymentCycle("월납").paymentDueName("20년납")
                .insuranceAmount(100000000L).firstPremium(200000L).originalPremium(200000L)
                .actualPremium(200000L).monthlyPremium(200000L).monthlyConvertedPremium(200000L)
                .convertedP1stYear(2400000L).totalConvertedPremium(2400000L)
                .contractStatus("정상").Status("완납")
                .lastPaymentInstallment(24L).upcomingInstallment(25)
                .recruitAgentCode("HW-AG-0001").recruitEmployeeCode("FC0001")
                .managerEmployeeCode("FC0001").collectionEmployeeCode("FC0001")
                .contractorName("김고객").contractorType("1").contractorMobile("010-1234-5678")
                .insuredName("김고객").insuredType("1").contractorRelation("본인")
                .renewalYn("N").prepaymentYn("N")
                .registerEmployeeCode("FC0001").registerDate(NOW).build());

        // 한화생명 연금보험 (정상)
        em.persist(ContractMaster.builder()
                .contractCode(90002)
                .insuranceCompanyCode("01").policyNumber("HW-2024-00002")
                .contractDate("20240220").insuranceStartDate("20240301").insuranceEndDate("20540301")
                .contractType("신규").insuranceTypeCode("LI").productCode("L002")
                .productName("한화생명 연금보험").paymentCycle("월납").paymentDueName("10년납")
                .pensionStartAge(65)
                .insuranceAmount(50000000L).firstPremium(300000L).originalPremium(300000L)
                .actualPremium(300000L).monthlyPremium(300000L).monthlyConvertedPremium(300000L)
                .convertedP1stYear(3600000L).totalConvertedPremium(3600000L)
                .contractStatus("정상").Status("완납")
                .lastPaymentInstallment(22L).upcomingInstallment(23)
                .recruitAgentCode("HW-AG-0002").recruitEmployeeCode("FC0002")
                .managerEmployeeCode("FC0002").collectionEmployeeCode("FC0002")
                .contractorName("이고객").contractorType("1").contractorMobile("010-2222-3333")
                .insuredName("이고객").insuredType("1").contractorRelation("본인")
                .renewalYn("N").prepaymentYn("N")
                .registerEmployeeCode("FC0002").registerDate(NOW).build());

        // DB손해보험 자동차보험 (정상)
        em.persist(ContractMaster.builder()
                .contractCode(90003)
                .insuranceCompanyCode("05").policyNumber("DB-2024-00001")
                .contractDate("20240301").insuranceStartDate("20240310").insuranceEndDate("20250310")
                .contractType("신규").insuranceTypeCode("NL").productCode("N001")
                .productName("DB손해보험 자동차보험").paymentCycle("월납").paymentDueName("1년납")
                .insuranceAmount(1200000L).firstPremium(100000L).originalPremium(100000L)
                .actualPremium(100000L).monthlyPremium(100000L)
                .convertedP1stYear(1200000L).totalConvertedPremium(1200000L)
                .contractStatus("정상").Status("완납")
                .recruitAgentCode("DB-AG-0001").recruitEmployeeCode("FC0001")
                .managerEmployeeCode("FC0001")
                .contractorName("박고객").contractorType("1").contractorMobile("010-4444-5555")
                .vehicleNumber("12가3456")
                .insuredName("박고객").insuredType("1").contractorRelation("본인")
                .renewalYn("N")
                .registerEmployeeCode("FC0001").registerDate(NOW).build());

        // 현대해상 실손보험 (해지)
        em.persist(ContractMaster.builder()
                .contractCode(90004)
                .insuranceCompanyCode("07").policyNumber("HD-2023-00001")
                .contractDate("20230601").insuranceStartDate("20230701").insuranceEndDate("20530701")
                .contractType("신규").insuranceTypeCode("NL").productCode("N002")
                .productName("현대해상 실손보험").paymentCycle("월납").paymentDueName("30년납")
                .insuranceAmount(30000000L).firstPremium(50000L).originalPremium(50000L)
                .actualPremium(50000L).monthlyPremium(50000L)
                .convertedP1stYear(600000L).totalConvertedPremium(600000L)
                .contractStatus("해지").contractStatusInsurer("해지").Status("미납")
                .lastPaymentInstallment(6L)
                .recruitAgentCode("HD-AG-0002").recruitEmployeeCode("FC0002")
                .managerEmployeeCode("FC0002")
                .contractorName("최고객").contractorType("1").contractorMobile("010-6666-7777")
                .insuredName("최고객").insuredType("1").contractorRelation("본인")
                .renewalYn("N")
                .registerEmployeeCode("FC0002").registerDate(NOW).build());

        // === 계약상태이력 ===
        em.persist(ContractStatusHistory.builder()
                .insuranceCompanyCode("01").policyNumber("HW-2024-00001").serialNumber(90001L)
                .startDate("20240201").contractStatus("정상").changeType("신규체결")
                .installment(1).paidPremium(200000L)
                .registerEmployeeCode("SYSTEM").registerDate(NOW).build());

        em.persist(ContractStatusHistory.builder()
                .insuranceCompanyCode("07").policyNumber("HD-2023-00001").serialNumber(90002L)
                .startDate("20230701").endDate("20240101")
                .contractStatus("정상").changeType("신규체결")
                .installment(1).paidPremium(50000L)
                .registerEmployeeCode("SYSTEM").registerDate(NOW).build());

        em.persist(ContractStatusHistory.builder()
                .insuranceCompanyCode("07").policyNumber("HD-2023-00001").serialNumber(90003L)
                .startDate("20240101").contractStatus("해지").changeType("미납해지")
                .installment(6).remarks("3회 이상 미납으로 자동해지")
                .registerEmployeeCode("SYSTEM").registerDate(NOW).build());

        // === 수납정보 ===
        for (int i = 0; i < 3; i++) {
            String month = String.format("2025%02d", 10 + i);
            em.persist(CollectionInfo.builder()
                    .collectionDate(month + "01").employeeCode("FC0001")
                    .insuranceCompany("01").policyNumber("HW-2024-00001")
                    .collectionNumber(22 + i).paymentInstallment(22 + i)
                    .paymentMonth(month).premium(200000L).productName("한화생명 종신보험")
                    .contractor("김고객").agentCode("HW-AG-0001").agentName("정설계")
                    .paymentCycle("월납").collectionStatus("정상").category("생보")
                    .collectionEmployeeCode("FC0001").recruitEmployeeCode("FC0001")
                    .collectionRegisterDate(NOW).build());
        }

        em.flush();

        // FK 제약조건 복원
        em.createNativeQuery("SET FOREIGN_KEY_CHECKS=1").executeUpdate();

        System.out.println("[Phase2 Step10~12 완료] 계약 4건 + 이력 3건 + 수납 3건");
    }

    @Test
    @Order(6)
    @Transactional
    @Commit
    @DisplayName("Phase2 Step13~15: 수수료환산규정 + 적립 + 지급상세")
    void step6_Commission() {
        // FK 제약조건 해제 (수수료환산규정 → 본부/지사/지점 참조)
        em.createNativeQuery("SET FOREIGN_KEY_CHECKS=0").executeUpdate();

        // === 수수료환산규정 ===
        em.persist(CommissionConversionRule.builder()
                .headquartersCode("S100000000").branchCode("S111000000").subBranchCode("S111100000")
                .insuranceCompanyCode("01").insuranceCompanyType("생보")
                .productType("종신").productCode("L001").productName("한화생명 종신보험")
                .paymentStart(1).paymentEnd(240).paymentCycle("월납").paymentBasis("보험료")
                .startDate("20240101").endDate("99991231").seq(1)
                .adjustmentRate(new BigDecimal("1.000")).endType("N")
                .registrar("SYSTEM").systemDate(NOW).build());

        em.persist(CommissionConversionRule.builder()
                .headquartersCode("S100000000").branchCode("S111000000").subBranchCode("S111100000")
                .insuranceCompanyCode("01").insuranceCompanyType("생보")
                .productType("연금").productCode("L002").productName("한화생명 연금보험")
                .paymentStart(1).paymentEnd(120).paymentCycle("월납").paymentBasis("보험료")
                .startDate("20240101").endDate("99991231").seq(2)
                .adjustmentRate(new BigDecimal("1.200")).endType("N")
                .registrar("SYSTEM").systemDate(NOW).build());

        // === 수수료적립 ===
        for (int m = 10; m <= 12; m++) {
            em.persist(CommissionAccumulation.builder()
                    .accumulationDate(String.format("2025-%02d-01", m))
                    .employeeCode("FC0001").accumulationType("일반")
                    .headquartersCode("S100000000")
                    .preTaxTotalPayment(480000).accumulationTargetAmount(48000).amount(48000)
                    .registrar("SYSTEM").systemDate(NOW).build());
        }

        for (int m = 11; m <= 12; m++) {
            em.persist(CommissionAccumulation.builder()
                    .accumulationDate(String.format("2025-%02d-01", m))
                    .employeeCode("FC0002").accumulationType("일반")
                    .headquartersCode("S100000000")
                    .preTaxTotalPayment(600000).accumulationTargetAmount(60000).amount(60000)
                    .registrar("SYSTEM").systemDate(NOW).build());
        }

        // === Pay_한화생명 ===
        for (int m = 10; m <= 12; m++) {
            em.persist(PayHanwhaLife.builder()
                    .performanceMonth(String.format("2025%02d", m))
                    .policyNumber("HW-2024-00001").contractCode("HW-AG-0001")
                    .closingDate(String.format("2025%02d01", m))
                    .serialNumber((long) (90000 + m)).status("정상").category("생보")
                    .detailType("1차년도모집").paymentInstallment(12 + m)
                    .organizationName("강남1지사").recruitEmployee("정설계")
                    .contractDate("20240115").contractorName("김고객")
                    .productName("한화생명 종신보험").insuranceType("종신")
                    .premium(200000L).convertedPremium(200000L)
                    .firstYearRecruitment(240000L).customerManagement(48000L).total(288000L)
                    .registrar("SYSTEM").systemDate(NOW).build());
        }

        for (int m = 11; m <= 12; m++) {
            em.persist(PayHanwhaLife.builder()
                    .performanceMonth(String.format("2025%02d", m))
                    .policyNumber("HW-2024-00002").contractCode("HW-AG-0002")
                    .closingDate(String.format("2025%02d01", m))
                    .serialNumber((long) (90100 + m)).status("정상").category("생보")
                    .detailType("1차년도모집").paymentInstallment(8 + m)
                    .organizationName("강남1지사").recruitEmployee("한설계")
                    .contractDate("20240220").contractorName("이고객")
                    .productName("한화생명 연금보험").insuranceType("연금")
                    .premium(300000L).convertedPremium(360000L)
                    .firstYearRecruitment(360000L).customerManagement(72000L).total(432000L)
                    .registrar("SYSTEM").systemDate(NOW).build());
        }

        em.flush();

        // FK 제약조건 복원
        em.createNativeQuery("SET FOREIGN_KEY_CHECKS=1").executeUpdate();

        System.out.println("[Phase2 Step13~15 완료] 환산규정 2건 + 적립 5건 + 지급 5건");
    }

    // =============================================
    // Helper Methods
    // =============================================

    private void cc(String rep, String det, String repName, String detName, String cat1) {
        em.persist(CommonCode.builder().representativeCode(rep).detailCode(det)
                .representativeName(repName).detailName(detName).category1(cat1)
                .gaUsageType("Y").registrar("SYSTEM").systemDate(NOW).build());
    }

    private void org(String cd, String nm, String gbn, String level, int treeLvl, String company,
                     String division, String region, String d0, String d1, String d2, String d3, String d4, String d5, String d6) {
        em.persist(OgDeptMst.builder().cdDept(cd).nmDept(nm).gbnDept(gbn).noLevel(level).noTreelvl(treeLvl)
                .cdCompany(company).cdDivision(division).cdRegion(region).dtFrom("20200101")
                .ynUse("Y").ynView("Y")
                .cdDept00(d0).cdDept01(d1).cdDept02(d2).cdDept03(d3).cdDept04(d4).cdDept05(d5).cdDept06(d6)
                .noRegist("SYSTEM").dtRegist(NOW).build());
    }

    private void emp(String code, String name, String gender, String birth, String joinDate,
                     String empType, String empStatus, String rank, String store, String hq,
                     String bu, String branch, String subBranch, String team,
                     String email, String mobile, String resigned, String active, String settlement) {
        em.persist(Employee.builder().employeeCode(code).employeeName(name).gender(gender)
                .actualBirthday(birth).joinDate(joinDate).commissionDate(joinDate)
                .employeeType(empType).employmentType(empStatus).rankCode(rank)
                .storeCode(store).directStore(store).companyCode("01").channel("01")
                .headquartersCode(hq).businessUnitCode(bu).branchCode(branch)
                .subBranchCode(subBranch).teamCode(team)
                .email(email).mobile(mobile)
                .mobile1(mobile.substring(0, 3)).mobile2(mobile.substring(3, 7)).mobile3(mobile.substring(7, 11))
                .resignedYn(resigned).foreignerYn("N").activeYn(active)
                .settlementTarget(settlement).commissionTargetYn(settlement)
                .logicalDeleteYn("N").registerEmployeeCode("SYSTEM").registerDate(NOW).build());
    }

    private void agent(String insCode, String agCode, Long seq, String startDate, String empCode) {
        em.persist(EmployeeUserInfo.builder().insuranceCompanyCode(insCode).agentCode(agCode)
                .serialNumber(seq).startDate(startDate).employeeCode(empCode)
                .commissionDate(startDate).representativeCodeYn("Y")
                .registerEmployeeCode("SYSTEM").registerDate(NOW).build());
    }

    private void menu(String cd, String nm, String parent, Long level, String gbn, Long display) {
        em.persist(SyMenuMst.builder().cdProgram(cd).nmProgram(nm).cdParent(parent)
                .noLevel(level).cdProgramgbn(gbn).ynUse("Y").noDisplay(display)
                .btnSave("Y").btnNew("Y").btnDel("Y").btnView("Y").btnExcel("Y")
                .regNoemp("SYSTEM").regDate(NOW).build());
    }

    private void auth(String authority, String program, String read, String write) {
        em.persist(SyAUTHGROUPPGM.builder().cdAuthority(authority).cdProgram(program)
                .ynRead(read).ynWrite(write).ynUse("Y")
                .noRegist("SYSTEM").dtRegist(NOW).build());
    }

    private void sysUser(String userId, String empNo, String admin, String auth, Long rowId) {
        em.persist(SySYSUSER.builder().idUser(userId).noEmp(empNo).ynAdmin(admin).ynUse("Y")
                .noRegist("SYSTEM").dtRegist(NOW).noModist("SYSTEM").dtModify(NOW).rowId(rowId)
                .cdAuthority(auth).dtPassword("20260401").noPassperiod("99991231")
                .noLoginerror(0).ynImsi("N").ynMulti("N").build());
    }
}
