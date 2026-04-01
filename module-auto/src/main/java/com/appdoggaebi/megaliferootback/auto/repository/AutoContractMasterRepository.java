package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AutoContractMasterRepository
        extends JpaRepository<AutoContractMaster, Long>,
        JpaSpecificationExecutor<AutoContractMaster> {

    List<AutoContractMaster> findByInsuranceCompanyCode(String insuranceCompanyCode);

    List<AutoContractMaster> findByContractStatus(String contractStatus);

    List<AutoContractMaster> findByContractorName(String contractorName);

    List<AutoContractMaster> findByInsuredName(String insuredName);

    List<AutoContractMaster> findByContractDateBetween(String contractDateFrom, String contractDateTo);

    List<AutoContractMaster> findByVehicleNumber(String vehicleNumber);

    List<AutoContractMaster> findByCollectionEmployeeCode(String collectionEmployeeCode);

    List<AutoContractMaster> findByPolicyNumber(String policyNumber);

    List<AutoContractMaster> findByInsuranceEndDateBetween(String endDateFrom, String endDateTo);
}
