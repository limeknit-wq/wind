package com.appdoggaebi.megaliferootback.testdata;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyAUTHGROUPPGM;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyMenuMst;
import com.appdoggaebi.megaliferootback.system.domain.entity.SySYSUSER;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

/**
 * Phase 1-4: 시스템관리 (메뉴 + 권한 + 로그인 사용자)
 *
 * 삽입 순서: 4번째 (사원 다음)
 *
 * SY_MENU_MST: 메뉴 계층 구조
 * SY_AUTHGROUPPGM: 권한그룹별 메뉴 접근 권한
 * SY_SYSUSER$$: 시스템 로그인 사용자 (사원과 연결)
 */
@SpringBootTest
@ActiveProfiles("test")
@Import(TestConfig.class)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class Phase1_SystemDataTest {

    @Autowired
    private EntityManager em;

    private static final LocalDateTime NOW = LocalDateTime.now();

    @Test
    @Order(1)
    @Transactional
    @DisplayName("4-1. 메뉴마스터 - 최상위 메뉴")
    void insertMenu_TopLevel() {
        // 루트 메뉴들
        insertMenu("ROOT", "메가라이프", null, 0L, "MENU", "Y", null, 1L);
        insertMenu("M_HR", "인사조직", "ROOT", 1L, "MENU", "Y", null, 1L);
        insertMenu("M_CONTRACT", "계약관리", "ROOT", 1L, "MENU", "Y", null, 2L);
        insertMenu("M_COMM", "수수료", "ROOT", 1L, "MENU", "Y", null, 3L);
        insertMenu("M_COMPLIANCE", "준법감시", "ROOT", 1L, "MENU", "Y", null, 4L);
        insertMenu("M_ACCT", "경리회계", "ROOT", 1L, "MENU", "Y", null, 5L);
        insertMenu("M_AUTO", "자동차", "ROOT", 1L, "MENU", "Y", null, 6L);
        insertMenu("M_BOARD", "커뮤니티", "ROOT", 1L, "MENU", "Y", null, 7L);
        insertMenu("M_SYSTEM", "시스템관리", "ROOT", 1L, "MENU", "Y", null, 8L);
        insertMenu("M_STATS", "통계", "ROOT", 1L, "MENU", "Y", null, 9L);
        insertMenu("M_MYPAGE", "My메가", "ROOT", 1L, "MENU", "Y", null, 10L);

        em.flush();
        System.out.println("[OK] 메뉴마스터 - 최상위 메뉴 삽입 완료 (11건)");
    }

    @Test
    @Order(2)
    @Transactional
    @DisplayName("4-2. 메뉴마스터 - 인사조직 하위 메뉴")
    void insertMenu_HR() {
        insertMenu("HR_EMP", "사원관리", "M_HR", 2L, "PAGE", "Y", "/hr/employee", 1L);
        insertMenu("HR_ORG", "조직관리", "M_HR", 2L, "PAGE", "Y", "/hr/organization", 2L);
        insertMenu("HR_STORE", "점포관리", "M_HR", 2L, "PAGE", "Y", "/hr/store", 3L);
        insertMenu("HR_AGENT", "사용인코드관리", "M_HR", 2L, "PAGE", "Y", "/hr/agent-code", 4L);

        em.flush();
        System.out.println("[OK] 메뉴마스터 - 인사조직 하위 삽입 완료");
    }

    @Test
    @Order(3)
    @Transactional
    @DisplayName("4-3. 메뉴마스터 - 계약/수수료/시스템 하위 메뉴")
    void insertMenu_Others() {
        // 계약관리
        insertMenu("CT_LIST", "계약조회", "M_CONTRACT", 2L, "PAGE", "Y", "/contract/list", 1L);
        insertMenu("CT_COLLECT", "수납관리", "M_CONTRACT", 2L, "PAGE", "Y", "/contract/collection", 2L);
        insertMenu("CT_CLOSE", "마감관리", "M_CONTRACT", 2L, "PAGE", "Y", "/contract/closing", 3L);

        // 수수료
        insertMenu("CM_SUMMARY", "수수료총괄", "M_COMM", 2L, "PAGE", "Y", "/commission/summary", 1L);
        insertMenu("CM_PAY", "수수료지급", "M_COMM", 2L, "PAGE", "Y", "/commission/payment", 2L);
        insertMenu("CM_RESERVE", "수수료적립", "M_COMM", 2L, "PAGE", "Y", "/commission/reserve", 3L);

        // 시스템관리
        insertMenu("SY_MENU", "메뉴관리", "M_SYSTEM", 2L, "PAGE", "Y", "/system/menu", 1L);
        insertMenu("SY_AUTH", "권한관리", "M_SYSTEM", 2L, "PAGE", "Y", "/system/auth", 2L);
        insertMenu("SY_USER", "사용자관리", "M_SYSTEM", 2L, "PAGE", "Y", "/system/user", 3L);
        insertMenu("SY_POPUP", "팝업관리", "M_SYSTEM", 2L, "PAGE", "Y", "/system/popup", 4L);

        em.flush();
        System.out.println("[OK] 메뉴마스터 - 계약/수수료/시스템 하위 삽입 완료");
    }

    @Test
    @Order(4)
    @Transactional
    @DisplayName("4-4. 권한그룹 - ADMIN / BRANCH / FC")
    void insertAuthGroup() {
        String[] allMenus = {"ROOT", "M_HR", "M_CONTRACT", "M_COMM", "M_COMPLIANCE",
                "M_ACCT", "M_AUTO", "M_BOARD", "M_SYSTEM", "M_STATS", "M_MYPAGE",
                "HR_EMP", "HR_ORG", "HR_STORE", "HR_AGENT",
                "CT_LIST", "CT_COLLECT", "CT_CLOSE",
                "CM_SUMMARY", "CM_PAY", "CM_RESERVE",
                "SY_MENU", "SY_AUTH", "SY_USER", "SY_POPUP"};

        // ADMIN 권한 - 전체 읽기/쓰기
        for (String menu : allMenus) {
            insertAuthGroupPgm("ADMIN", menu, "Y", "Y", "Y");
        }

        // BRANCH 권한 - 시스템관리 제외
        String[] branchMenus = {"ROOT", "M_HR", "M_CONTRACT", "M_COMM", "M_MYPAGE",
                "HR_EMP", "HR_ORG", "HR_STORE", "HR_AGENT",
                "CT_LIST", "CT_COLLECT", "CT_CLOSE",
                "CM_SUMMARY", "CM_PAY", "CM_RESERVE"};
        for (String menu : branchMenus) {
            insertAuthGroupPgm("BRANCH", menu, "Y", "Y", "Y");
        }

        // FC 권한 - 본인 관련만
        String[] fcMenus = {"ROOT", "M_CONTRACT", "M_COMM", "M_MYPAGE",
                "CT_LIST", "CM_SUMMARY"};
        for (String menu : fcMenus) {
            insertAuthGroupPgm("FC", menu, "Y", "N", "Y");
        }

        em.flush();
        System.out.println("[OK] 권한그룹 삽입 완료 (ADMIN/BRANCH/FC)");
    }

    @Test
    @Order(5)
    @Transactional
    @DisplayName("4-5. 시스템사용자 - 로그인 계정")
    void insertSysUser() {
        // 관리자 계정
        em.persist(SySYSUSER.builder()
                .idUser("admin")
                .noEmp("ADM001")
                .ynAdmin("Y")
                .ynUse("Y")
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .noModist("SYSTEM")
                .dtModify(NOW)
                .rowId(1L)
                .cdAuthority("ADMIN")
                .dtPassword("20260401")
                .noPassperiod("99991231")
                .noLoginerror(0)
                .ynImsi("N")
                .ynMulti("N")
                .build());

        // 지사장 계정
        em.persist(SySYSUSER.builder()
                .idUser("branch01")
                .noEmp("BRM001")
                .ynAdmin("N")
                .ynUse("Y")
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .noModist("SYSTEM")
                .dtModify(NOW)
                .rowId(2L)
                .cdAuthority("BRANCH")
                .dtPassword("20260401")
                .noPassperiod("99991231")
                .noLoginerror(0)
                .ynImsi("N")
                .ynMulti("N")
                .build());

        // 팀장 계정
        em.persist(SySYSUSER.builder()
                .idUser("team01")
                .noEmp("TML001")
                .ynAdmin("N")
                .ynUse("Y")
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .noModist("SYSTEM")
                .dtModify(NOW)
                .rowId(3L)
                .cdAuthority("BRANCH")
                .dtPassword("20260401")
                .noPassperiod("99991231")
                .noLoginerror(0)
                .ynImsi("N")
                .ynMulti("N")
                .build());

        // FC 계정 1
        em.persist(SySYSUSER.builder()
                .idUser("fc0001")
                .noEmp("FC0001")
                .ynAdmin("N")
                .ynUse("Y")
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .noModist("SYSTEM")
                .dtModify(NOW)
                .rowId(4L)
                .cdAuthority("FC")
                .dtPassword("20260401")
                .noPassperiod("99991231")
                .noLoginerror(0)
                .ynImsi("N")
                .ynMulti("N")
                .build());

        // FC 계정 2
        em.persist(SySYSUSER.builder()
                .idUser("fc0002")
                .noEmp("FC0002")
                .ynAdmin("N")
                .ynUse("Y")
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .noModist("SYSTEM")
                .dtModify(NOW)
                .rowId(5L)
                .cdAuthority("FC")
                .dtPassword("20260401")
                .noPassperiod("99991231")
                .noLoginerror(0)
                .ynImsi("N")
                .ynMulti("N")
                .build());

        em.flush();
        System.out.println("[OK] 시스템사용자 삽입 완료 (5건)");
    }

    // === Helpers ===
    private void insertMenu(String cdProgram, String nmProgram, String cdParent,
                            Long noLevel, String cdProgramgbn, String ynUse,
                            String url, Long noDisplay) {
        em.persist(SyMenuMst.builder()
                .cdProgram(cdProgram)
                .nmProgram(nmProgram)
                .cdParent(cdParent)
                .noLevel(noLevel)
                .cdProgramgbn(cdProgramgbn)
                .ynUse(ynUse)
                .url(url)
                .noDisplay(noDisplay)
                .btnSave("Y")
                .btnNew("Y")
                .btnDel("Y")
                .btnView("Y")
                .btnExcel("Y")
                .regNoemp("SYSTEM")
                .regDate(NOW)
                .build());
    }

    private void insertAuthGroupPgm(String authority, String program,
                                     String read, String write, String use) {
        em.persist(SyAUTHGROUPPGM.builder()
                .cdAuthority(authority)
                .cdProgram(program)
                .ynRead(read)
                .ynWrite(write)
                .ynUse(use)
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .build());
    }
}
