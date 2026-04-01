package com.appdoggaebi.megaliferootback.testdata;

import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeUserInfo;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

/**
 * Phase 1-3: 사원 데이터
 *
 * 삽입 순서: 3번째 (조직/점포 다음)
 *
 * 사원마스터: 임직원 + FC(설계사) 정보
 * 사원_사용인코드: 보험사별 사용인(설계사) 코드 매핑
 */
@SpringBootTest
@ActiveProfiles("test")
@Import(TestConfig.class)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class Phase1_EmployeeDataTest {

    @Autowired
    private EntityManager em;

    private static final LocalDateTime NOW = LocalDateTime.now();

    @Test
    @Order(1)
    @Transactional
    @DisplayName("3-1. 사원마스터 - 관리자/임원")
    void insertEmployee_Admin() {
        // 대표이사
        em.persist(Employee.builder()
                .employeeCode("ADM001")
                .employeeName("김대표")
                .gender("남")
                .actualBirthday("19700101")
                .joinDate("20200101")
                .commissionDate("20200101")
                .employeeType("01")  // 정규직
                .employmentType("01") // 재직
                .rankCode("01")  // 대표이사
                .positionCode("01")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .storeCode("S100000000")
                .directStore("S100000000")
                .email("admin@megalife.co.kr")
                .mobile("01012345678")
                .mobile1("010")
                .mobile2("1234")
                .mobile3("5678")
                .resignedYn("N")
                .foreignerYn("N")
                .activeYn("Y")
                .settlementTarget("N")
                .commissionTargetYn("N")
                .logicalDeleteYn("N")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // 본부장
        em.persist(Employee.builder()
                .employeeCode("MGR001")
                .employeeName("이본부장")
                .gender("남")
                .actualBirthday("19750315")
                .joinDate("20200301")
                .commissionDate("20200301")
                .employeeType("01")
                .employmentType("01")
                .rankCode("03")  // 이사
                .positionCode("02")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .businessUnitCode("S110000000")
                .storeCode("S100000000")
                .directStore("S100000000")
                .email("manager@megalife.co.kr")
                .mobile("01098765432")
                .mobile1("010")
                .mobile2("9876")
                .mobile3("5432")
                .resignedYn("N")
                .foreignerYn("N")
                .activeYn("Y")
                .settlementTarget("N")
                .commissionTargetYn("N")
                .logicalDeleteYn("N")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 사원마스터 - 관리자/임원 삽입 완료 (2건)");
    }

    @Test
    @Order(2)
    @Transactional
    @DisplayName("3-2. 사원마스터 - 지사장/팀장")
    void insertEmployee_BranchManager() {
        // 지사장
        em.persist(Employee.builder()
                .employeeCode("BRM001")
                .employeeName("박지사장")
                .gender("남")
                .actualBirthday("19800520")
                .joinDate("20210101")
                .commissionDate("20210101")
                .employeeType("01")
                .employmentType("01")
                .rankCode("04")  // 부장
                .positionCode("03")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .businessUnitCode("S110000000")
                .branchCode("S111000000")
                .storeCode("S111000000")
                .directStore("S110000000")
                .email("branch@megalife.co.kr")
                .mobile("01011112222")
                .mobile1("010")
                .mobile2("1111")
                .mobile3("2222")
                .resignedYn("N")
                .foreignerYn("N")
                .activeYn("Y")
                .settlementTarget("Y")
                .commissionTargetYn("Y")
                .logicalDeleteYn("N")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // 팀장
        em.persist(Employee.builder()
                .employeeCode("TML001")
                .employeeName("최팀장")
                .gender("여")
                .actualBirthday("19850915")
                .joinDate("20210601")
                .commissionDate("20210601")
                .employeeType("03")  // FC
                .employmentType("01")
                .rankCode("10")  // FC
                .positionCode("05")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .businessUnitCode("S110000000")
                .branchCode("S111000000")
                .subBranchCode("S111100000")
                .teamCode("S111110000")
                .storeCode("S111110000")
                .directStore("S111100000")
                .email("team@megalife.co.kr")
                .mobile("01033334444")
                .mobile1("010")
                .mobile2("3333")
                .mobile3("4444")
                .resignedYn("N")
                .foreignerYn("N")
                .activeYn("Y")
                .settlementTarget("Y")
                .commissionTargetYn("Y")
                .commissionGrade(3)
                .teamLeaderGrade("A")
                .logicalDeleteYn("N")
                .bank("신한은행")
                .accountNumber("110123456789")
                .accountHolder("최팀장")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 사원마스터 - 지사장/팀장 삽입 완료 (2건)");
    }

    @Test
    @Order(3)
    @Transactional
    @DisplayName("3-3. 사원마스터 - FC(설계사)")
    void insertEmployee_FC() {
        // FC 1
        em.persist(Employee.builder()
                .employeeCode("FC0001")
                .employeeName("정설계")
                .gender("남")
                .actualBirthday("19900101")
                .joinDate("20220101")
                .commissionDate("20220101")
                .employeeType("03")
                .employmentType("01")
                .rankCode("10")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .businessUnitCode("S110000000")
                .branchCode("S111000000")
                .subBranchCode("S111100000")
                .teamCode("S111110000")
                .storeCode("S111110000")
                .directStore("S111110000")
                .email("fc001@megalife.co.kr")
                .mobile("01055556666")
                .mobile1("010")
                .mobile2("5555")
                .mobile3("6666")
                .lifeInsuranceCompany("01")
                .lifeInsuranceQualification("정규")
                .nonLifeInsuranceCompany("05")
                .nonLifeInsuranceQualification("정규")
                .resignedYn("N")
                .foreignerYn("N")
                .activeYn("Y")
                .settlementTarget("Y")
                .commissionTargetYn("Y")
                .commissionGrade(1)
                .logicalDeleteYn("N")
                .bank("국민은행")
                .accountNumber("123456789012")
                .accountHolder("정설계")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // FC 2
        em.persist(Employee.builder()
                .employeeCode("FC0002")
                .employeeName("한설계")
                .gender("여")
                .actualBirthday("19920315")
                .joinDate("20220601")
                .commissionDate("20220601")
                .employeeType("03")
                .employmentType("01")
                .rankCode("10")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .businessUnitCode("S110000000")
                .branchCode("S111000000")
                .subBranchCode("S111100000")
                .teamCode("S111110000")
                .storeCode("S111110000")
                .directStore("S111110000")
                .email("fc002@megalife.co.kr")
                .mobile("01077778888")
                .mobile1("010")
                .mobile2("7777")
                .mobile3("8888")
                .lifeInsuranceCompany("01")
                .lifeInsuranceQualification("정규")
                .resignedYn("N")
                .foreignerYn("N")
                .activeYn("Y")
                .settlementTarget("Y")
                .commissionTargetYn("Y")
                .commissionGrade(2)
                .logicalDeleteYn("N")
                .bank("우리은행")
                .accountNumber("987654321098")
                .accountHolder("한설계")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // FC 3 - 퇴직자
        em.persist(Employee.builder()
                .employeeCode("FC0003")
                .employeeName("강퇴직")
                .gender("남")
                .actualBirthday("19880720")
                .joinDate("20210101")
                .commissionDate("20210101")
                .resignDate("20250630")
                .dismissalDate("20250630")
                .employeeType("03")
                .employmentType("02") // 퇴직
                .rankCode("10")
                .companyCode("01")
                .channel("01")
                .headquartersCode("S100000000")
                .businessUnitCode("S110000000")
                .branchCode("S111000000")
                .subBranchCode("S111100000")
                .storeCode("S111100000")
                .directStore("S111100000")
                .resignedYn("Y")
                .foreignerYn("N")
                .activeYn("N")
                .settlementTarget("N")
                .commissionTargetYn("N")
                .logicalDeleteYn("N")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 사원마스터 - FC 삽입 완료 (3건)");
    }

    @Test
    @Order(4)
    @Transactional
    @DisplayName("3-4. 사원_사용인코드 (보험사별 설계사 코드)")
    void insertEmployeeUserInfo() {
        // FC0001 - 한화생명 사용인
        em.persist(EmployeeUserInfo.builder()
                .insuranceCompanyCode("01")
                .agentCode("HW-AG-0001")
                .serialNumber(1L)
                .startDate("20220101")
                .employeeCode("FC0001")
                .commissionDate("20220101")
                .representativeCodeYn("Y")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // FC0001 - DB손해보험 사용인
        em.persist(EmployeeUserInfo.builder()
                .insuranceCompanyCode("05")
                .agentCode("DB-AG-0001")
                .serialNumber(1L)
                .startDate("20220101")
                .employeeCode("FC0001")
                .commissionDate("20220101")
                .representativeCodeYn("Y")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // FC0002 - 한화생명 사용인
        em.persist(EmployeeUserInfo.builder()
                .insuranceCompanyCode("01")
                .agentCode("HW-AG-0002")
                .serialNumber(1L)
                .startDate("20220601")
                .employeeCode("FC0002")
                .commissionDate("20220601")
                .representativeCodeYn("Y")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        // FC0002 - 현대해상 사용인
        em.persist(EmployeeUserInfo.builder()
                .insuranceCompanyCode("07")
                .agentCode("HD-AG-0002")
                .serialNumber(1L)
                .startDate("20220601")
                .employeeCode("FC0002")
                .commissionDate("20220601")
                .representativeCodeYn("Y")
                .registerEmployeeCode("SYSTEM")
                .registerDate(NOW)
                .build());

        em.flush();
        System.out.println("[OK] 사원_사용인코드 삽입 완료 (4건)");
    }
}
