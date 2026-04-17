package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionShareHolder;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.List;

public interface CommissionShareHolderQueryRepository
        extends JpaRepository<CommissionShareHolder, CommissionShareHolder.Id>,
                JpaSpecificationExecutor<CommissionShareHolder> {

    List<CommissionShareHolder> findByContractCode(Integer contractCode);

    List<CommissionShareHolder> findByInsuranceCompanyCodeAndPolicyNumber(String insuranceCompanyCode, String policyNumber);

    List<CommissionShareHolder> findByEmployeeCode(String employeeCode);

    List<CommissionShareHolder> findByEmployeeCodeIn(java.util.Collection<String> employeeCodes);
}
