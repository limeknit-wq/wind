package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeInsuranceCompanySSOD;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeInsuranceCompanySSODRepository
        extends JpaRepository<EmployeeInsuranceCompanySSOD, EmployeeInsuranceCompanySSOD.Id>,
                JpaSpecificationExecutor<EmployeeInsuranceCompanySSOD> {
}
