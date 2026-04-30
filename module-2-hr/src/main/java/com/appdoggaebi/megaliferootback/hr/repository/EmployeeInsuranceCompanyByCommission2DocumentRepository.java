package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeInsuranceCompanyByCommission2Document;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface EmployeeInsuranceCompanyByCommission2DocumentRepository
        extends JpaRepository<EmployeeInsuranceCompanyByCommission2Document, Integer>,
                JpaSpecificationExecutor<EmployeeInsuranceCompanyByCommission2Document> {

    List<EmployeeInsuranceCompanyByCommission2Document> findByInsuranceCompanyCode(String insuranceCompanyCode);
}
