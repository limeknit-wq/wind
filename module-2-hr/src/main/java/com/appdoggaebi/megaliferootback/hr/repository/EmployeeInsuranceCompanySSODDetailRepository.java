package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeInsuranceCompanySSODDetail;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface EmployeeInsuranceCompanySSODDetailRepository
        extends JpaRepository<EmployeeInsuranceCompanySSODDetail, EmployeeInsuranceCompanySSODDetail.Id>,
                JpaSpecificationExecutor<EmployeeInsuranceCompanySSODDetail> {

    List<EmployeeInsuranceCompanySSODDetail> findByApplicationSerialNumber(Integer applicationSerialNumber);
}
