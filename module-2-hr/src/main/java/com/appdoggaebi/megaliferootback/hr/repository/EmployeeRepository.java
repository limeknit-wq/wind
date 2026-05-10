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

    List<Employee> findByStoreCodeIn(Collection<String> storeCodes);

    List<Employee> findByDirectStoreIn(Collection<String> directStores);

    List<Employee> findByBranchCode(String branchCode);

    List<Employee> findByBusinessUnitCode(String businessUnitCode);

    List<Employee> findByHeadquartersCode(String headquartersCode);

}
