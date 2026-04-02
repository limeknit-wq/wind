package com.appdoggaebi.megaliferootback.testdata;

import com.appdoggaebi.megaliferootback.common.domain.entity.CommonCode;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.annotation.Commit;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

/**
 * 조직(지점코드) 트리 데이터 삽입 테스트
 *
 * 메가넷 화면 '조직(지점코드)관리'의 왼쪽 조직 트리 구조를 점포마스터 테이블에 삽입합니다.
 *
 * 조직 계층:
 *   메가(주) [회사, 0000000000]
 *   ├── 메가라이프 [본부]
 *   ├── 메가다이렉트 [본부]
 *   ├── 메가월스 [본부]
 *   ├── 우리나라 [본부]
 *   ├── 인수에셋 [본부]
 *   ├── 금융프라자 [본부]
 *   ├── 푸른에셋 [본부]
 *   │   └── 메가솔로몬 [지사]
 *   ├── 메가앤에스아이 [본부]
 *   │   └── 메가광주 [지사]
 *   ├── 메타리치 [본부]
 *   ├── 메가밸류 [본부]
 *   ├── 메가본사 [본부]
 *   ├── 메가금융서비스 [본부]
 *   ├── 메가인수 [본부]
 *   ├── 미래라이프 [본부]
 *   ├── 메가에프 [본부]
 *   ├── 메가새롬 [본부]
 *   └── 메가탐 [본부]
 *
 * 테이블: 점포마스터 (StoreMaster) - 단일 테이블로 트리 구조 관리
 *   - 직상점포코드로 부모-자식 관계 형성
 *   - 점포분류로 레벨 구분 (01=전체/회사, 02=본부, 04=지사)
 *
 * 실행 방법:
 *   ./gradlew :app:test --tests "*.OrganizationTreeDataTest" -Dspring.profiles.active=test
 */
@SpringBootTest
@ActiveProfiles("test")
@Import(TestConfig.class)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class OrganizationTreeDataTest {

    @Autowired
    private EntityManager em;

    private static final LocalDateTime NOW = LocalDateTime.now();

    // === 점포코드 상수 ===
    // 회사
    private static final String MEGA_CORP        = "0000000000";
    // 본부 (17개)
    private static final String HQ_MEGALIFE      = "0010000000";
    private static final String HQ_MEGADIRECT    = "0020000000";
    private static final String HQ_MEGAWELLS     = "0030000000";
    private static final String HQ_WOORI         = "0040000000";
    private static final String HQ_INSU_ASSET    = "0050000000";
    private static final String HQ_FINANCE_PLAZA = "0060000000";
    private static final String HQ_PUREUN_ASSET  = "0070000000";
    private static final String HQ_MEGA_NSI      = "0080000000";
    private static final String HQ_METARICH      = "0090000000";
    private static final String HQ_MEGA_VALUE    = "0100000000";
    private static final String HQ_MEGA_HQ       = "0110000000";
    private static final String HQ_MEGA_FINANCE  = "0120000000";
    private static final String HQ_MEGA_INSU     = "0130000000";
    private static final String HQ_MIRAE_LIFE    = "0140000000";
    private static final String HQ_MEGA_F        = "0150000000";
    private static final String HQ_MEGA_SAEROM   = "0160000000";
    private static final String HQ_MEGA_TAM      = "0170000000";
    // 지사 (2개)
    private static final String BR_MEGA_SOLOMON  = "0071000000";
    private static final String BR_MEGA_GWANGJU  = "0081000000";

    @Test
    @Order(1)
    @Transactional
    @Commit
    @DisplayName("Step1: 점포분류 공통코드 추가 (전체/회사)")
    void step1_CommonCode() {
        em.persist(CommonCode.builder()
                .representativeCode("T0001").detailCode("01")
                .representativeName("점포분류").detailName("전체")
                .gaUsageType("Y").registrar("SYSTEM").systemDate(NOW).build());
        em.flush();
        System.out.println("[Step1 완료] 점포분류 '전체' 공통코드 1건");
    }

    @Test
    @Order(2)
    @Transactional
    @Commit
    @DisplayName("Step2: 점포마스터 조직 트리 삽입 (20건)")
    void step2_StoreMaster() {
        // ========================================
        // 회사 (Level 0) - 메가(주)
        // ========================================
        em.persist(StoreMaster.builder()
                .storeCode(MEGA_CORP)
                .storeName("메가(주)")
                .storeName2("메가(주)")
                .storeClassification("01")      // 전체 (회사)
                .storeLevel("01")
                .treeLevel(0)
                .directStoreCode(MEGA_CORP)     // 자기참조 (root)
                .companyCode("01")
                .useYn("Y")
                .displayYn("Y")
                .openDate("20000101")
                .closedDate("99991231")
                .sortOrder1(1L)
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // ========================================
        // 본부 (Level 1) - 17개
        // ========================================
        hq(HQ_MEGALIFE,      "메가라이프",       1L);
        hq(HQ_MEGADIRECT,    "메가다이렉트",     2L);
        hq(HQ_MEGAWELLS,     "메가월스",         3L);
        hq(HQ_WOORI,         "우리나라",         4L);
        hq(HQ_INSU_ASSET,    "인수에셋",         5L);
        hq(HQ_FINANCE_PLAZA, "금융프라자",       6L);
        hq(HQ_PUREUN_ASSET,  "푸른에셋",         7L);
        hq(HQ_MEGA_NSI,      "메가앤에스아이",   8L);
        hq(HQ_METARICH,      "메타리치",         9L);
        hq(HQ_MEGA_VALUE,    "메가밸류",        10L);
        hq(HQ_MEGA_HQ,       "메가본사",        11L);
        hq(HQ_MEGA_FINANCE,  "메가금융서비스",  12L);
        hq(HQ_MEGA_INSU,     "메가인수",        13L);
        hq(HQ_MIRAE_LIFE,    "미래라이프",      14L);
        hq(HQ_MEGA_F,        "메가에프",        15L);
        hq(HQ_MEGA_SAEROM,   "메가새롬",        16L);
        hq(HQ_MEGA_TAM,      "메가탐",          17L);

        // ========================================
        // 지사 (Level 2) - 2개
        // ========================================
        branch(BR_MEGA_SOLOMON, "메가솔로몬", 1L, HQ_PUREUN_ASSET);
        branch(BR_MEGA_GWANGJU, "메가광주",   1L, HQ_MEGA_NSI);

        em.flush();
        System.out.println("[Step2 완료] 점포마스터 20건 삽입");
    }

    // =============================================
    // Helper Methods
    // =============================================

    /** 본부 삽입 */
    private void hq(String code, String name, Long sortOrder) {
        em.persist(StoreMaster.builder()
                .storeCode(code)
                .storeName(name)
                .storeName2(name)
                .storeClassification("02")      // 본부
                .storeLevel("02")
                .treeLevel(1)
                .directStoreCode(MEGA_CORP)     // 상위 = 메가(주)
                .companyCode("01")
                .headquartersCode(code)         // 본부코드 = 자기자신
                .useYn("Y")
                .displayYn("Y")
                .openDate("20000101")
                .closedDate("99991231")
                .sortOrder1(sortOrder)
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());
    }

    /** 지사 삽입 */
    private void branch(String code, String name, Long sortOrder, String parentHqCode) {
        em.persist(StoreMaster.builder()
                .storeCode(code)
                .storeName(name)
                .storeName2(name)
                .storeClassification("04")      // 지사
                .storeLevel("04")
                .treeLevel(2)
                .directStoreCode(parentHqCode)  // 상위 = 소속 본부
                .companyCode("01")
                .headquartersCode(parentHqCode) // 본부코드
                .branchCode(code)               // 지사코드 = 자기자신
                .useYn("Y")
                .displayYn("Y")
                .openDate("20000101")
                .closedDate("99991231")
                .sortOrder1(sortOrder)
                .commission("Y")
                .incomeSettlementTarget("Y")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());
    }
}
