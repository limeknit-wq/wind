package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

@Repository
public interface EmployeeRepository extends JpaRepository<Employee, String>, JpaSpecificationExecutor<Employee> {

    List<Employee> findByEmployeeCodeIn(Collection<String> employeeCodes);

    List<Employee> findByEmployeeName(String employeeName);

    List<Employee> findByEmployeeNameContaining(String employeeName);

    List<Employee> findByStoreCode(String storeCode);

    List<Employee> findByStoreCodeIn(Collection<String> storeCodes);

    List<Employee> findByDirectStoreIn(Collection<String> directStores);

    List<Employee> findByEmploymentType(String employmentType);

    List<Employee> findByStoreCodeAndEmploymentType(String storeCode, String employmentType);

    List<Employee> findByBranchCode(String branchCode);

    List<Employee> findByBusinessUnitCode(String businessUnitCode);

    List<Employee> findByHeadquartersCode(String headquartersCode);

    List<Employee> findByChannel(String channel);

    List<Employee> findByResignedYn(String resignedYn);

    List<Employee> findByJoinType(String joinType);

    List<Employee> findBySubBranchCode(String subBranchCode);
}
