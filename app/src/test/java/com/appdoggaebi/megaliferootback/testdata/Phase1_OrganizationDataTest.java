package com.appdoggaebi.megaliferootback.testdata;

import com.appdoggaebi.megaliferootback.hr.domain.entity.OgDeptMst;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

/**
 * Phase 1-2: 조직 구조 (OG_DEPT_MST + 점포마스터)
 *
 * 삽입 순서: 2번째 (공용코드 다음)
 *
 * 조직 계층: 회사 > 채널 > 본부 > 사업단 > 지사 > 지점 > 팀
 */
@SpringBootTest
@ActiveProfiles("test")
@Import(TestConfig.class)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class Phase1_OrganizationDataTest {

    @Autowired
    private EntityManager em;

    private static final LocalDateTime NOW = LocalDateTime.now();

    @Test
    @Order(1)
    @Transactional
    @DisplayName("2-1. 조직마스터 - 최상위 ~ 본부")
    void insertOgDeptMst_TopLevel() {
        // 회사
        em.persist(OgDeptMst.builder()
                .cdDept("0000000001")
                .nmDept("메가라이프")
                .nmDeptS("메가")
                .gbnDept("00")
                .noLevel("0")
                .noTreelvl(0)
                .cdCompany("01")
                .dtFrom("20200101")
                .ynUse("Y")
                .ynView("Y")
                .cdDept00("0000000001")
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .build());

        // 채널 - GA
        em.persist(OgDeptMst.builder()
                .cdDept("0000000010")
                .nmDept("GA채널")
                .nmDeptS("GA")
                .gbnDept("01")
                .noLevel("1")
                .noTreelvl(1)
                .cdCompany("01")
                .cdDivision("0000000010")
                .dtFrom("20200101")
                .ynUse("Y")
                .ynView("Y")
                .cdDept00("0000000001")
                .cdDept01("0000000010")
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .build());

        // 본부 1
        em.persist(OgDeptMst.builder()
                .cdDept("1000000000")
                .nmDept("제1본부")
                .nmDeptS("1본부")
                .gbnDept("02")
                .noLevel("2")
                .noTreelvl(2)
                .cdCompany("01")
                .cdDivision("0000000010")
                .cdRegion("1000000000")
                .dtFrom("20200101")
                .ynUse("Y")
                .ynView("Y")
                .cdDept00("0000000001")
                .cdDept01("0000000010")
                .cdDept02("1000000000")
                .noSort(1)
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .build());

        // 본부 2
        em.persist(OgDeptMst.builder()
                .cdDept("2000000000")
                .nmDept("제2본부")
                .nmDeptS("2본부")
                .gbnDept("02")
                .noLevel("2")
                .noTreelvl(2)
                .cdCompany("01")
                .cdDivision("0000000010")
                .cdRegion("2000000000")
                .dtFrom("20200101")
                .ynUse("Y")
                .ynView("Y")
                .cdDept00("0000000001")
                .cdDept01("0000000010")
                .cdDept02("2000000000")
                .noSort(2)
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 조직마스터 - 회사/채널/본부 삽입 완료");
    }

    @Test
    @Order(2)
    @Transactional
    @DisplayName("2-2. 조직마스터 - 사업단/지사/지점/팀")
    void insertOgDeptMst_LowerLevel() {
        // 사업단
        em.persist(OgDeptMst.builder()
                .cdDept("1100000000")
                .nmDept("강남사업단")
                .nmDeptS("강남")
                .gbnDept("03")
                .noLevel("3")
                .noTreelvl(3)
                .cdCompany("01")
                .cdDivision("0000000010")
                .cdRegion("1000000000")
                .dtFrom("20200101")
                .ynUse("Y")
                .ynView("Y")
                .cdDept00("0000000001")
                .cdDept01("0000000010")
                .cdDept02("1000000000")
                .cdDept03("1100000000")
                .noSort(1)
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .build());

        // 지사
        em.persist(OgDeptMst.builder()
                .cdDept("1110000000")
                .nmDept("강남1지사")
                .nmDeptS("강남1")
                .gbnDept("04")
                .noLevel("4")
                .noTreelvl(4)
                .cdCompany("01")
                .cdDivision("0000000010")
                .cdRegion("1000000000")
                .dtFrom("20200101")
                .ynUse("Y")
                .ynView("Y")
                .cdDept00("0000000001")
                .cdDept01("0000000010")
                .cdDept02("1000000000")
                .cdDept03("1100000000")
                .cdDept04("1110000000")
                .noSort(1)
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .build());

        // 지점
        em.persist(OgDeptMst.builder()
                .cdDept("1111000000")
                .nmDept("역삼지점")
                .nmDeptS("역삼")
                .gbnDept("05")
                .noLevel("5")
                .noTreelvl(5)
                .cdCompany("01")
                .cdDivision("0000000010")
                .cdRegion("1000000000")
                .dtFrom("20200101")
                .ynUse("Y")
                .ynView("Y")
                .cdDept00("0000000001")
                .cdDept01("0000000010")
                .cdDept02("1000000000")
                .cdDept03("1100000000")
                .cdDept04("1110000000")
                .cdDept05("1111000000")
                .noSort(1)
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .build());

        // 팀
        em.persist(OgDeptMst.builder()
                .cdDept("1111100000")
                .nmDept("역삼1팀")
                .nmDeptS("역삼1")
                .gbnDept("06")
                .noLevel("6")
                .noTreelvl(6)
                .cdCompany("01")
                .cdDivision("0000000010")
                .cdRegion("1000000000")
                .dtFrom("20200101")
                .ynUse("Y")
                .ynView("Y")
                .cdDept00("0000000001")
                .cdDept01("0000000010")
                .cdDept02("1000000000")
                .cdDept03("1100000000")
                .cdDept04("1110000000")
                .cdDept05("1111000000")
                .cdDept06("1111100000")
                .noSort(1)
                .noRegist("SYSTEM")
                .dtRegist(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 조직마스터 - 사업단/지사/지점/팀 삽입 완료");
    }

    @Test
    @Order(3)
    @Transactional
    @DisplayName("2-3. 점포마스터 - 본부 ~ 팀")
    void insertStoreMaster() {
        // 본부 점포
        em.persist(StoreMaster.builder()
                .storeCode("S100000000")
                .storeName("제1본부")
                .storeName2("1본부")
                .storeClassification("02")
                .useYn("Y")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .openDate("20200101")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // 사업단 점포
        em.persist(StoreMaster.builder()
                .storeCode("S110000000")
                .storeName("강남사업단")
                .storeName2("강남")
                .storeClassification("03")
                .directStoreCode("S100000000")
                .useYn("Y")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .businessUnitCode("S110000000")
                .openDate("20200101")
                .storeCode01("S100000000")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // 지사 점포
        em.persist(StoreMaster.builder()
                .storeCode("S111000000")
                .storeName("강남1지사")
                .storeName2("강남1")
                .storeClassification("04")
                .directStoreCode("S110000000")
                .useYn("Y")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .businessUnitCode("S110000000")
                .branchCode("S111000000")
                .openDate("20200101")
                .storeCode01("S100000000")
                .storeCode02("S110000000")
                .commission("Y")
                .incomeSettlementTarget("Y")
                .branchCodeGrade("A")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // 지점 점포
        em.persist(StoreMaster.builder()
                .storeCode("S111100000")
                .storeName("역삼지점")
                .storeName2("역삼")
                .storeClassification("05")
                .directStoreCode("S111000000")
                .useYn("Y")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .businessUnitCode("S110000000")
                .branchCode("S111000000")
                .subBranchCode("S111100000")
                .openDate("20200101")
                .storeCode01("S100000000")
                .storeCode02("S110000000")
                .storeCode03("S111000000")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // 팀 점포
        em.persist(StoreMaster.builder()
                .storeCode("S111110000")
                .storeName("역삼1팀")
                .storeName2("역삼1")
                .storeClassification("06")
                .directStoreCode("S111100000")
                .useYn("Y")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .businessUnitCode("S110000000")
                .branchCode("S111000000")
                .subBranchCode("S111100000")
                .teamCode("S111110000")
                .openDate("20200101")
                .storeCode01("S100000000")
                .storeCode02("S110000000")
                .storeCode03("S111000000")
                .storeCode04("S111100000")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 점포마스터 삽입 완료 (5건)");
    }
}
