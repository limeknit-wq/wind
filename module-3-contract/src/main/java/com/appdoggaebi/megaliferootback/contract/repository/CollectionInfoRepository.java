package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.List;

public interface CollectionInfoRepository
        extends JpaRepository<CollectionInfo, CollectionInfo.Id>,
                JpaSpecificationExecutor<CollectionInfo> {

    List<CollectionInfo> findByPolicyNumber(String policyNumber);

    List<CollectionInfo> findByEmployeeCode(String employeeCode);

    List<CollectionInfo> findByInsuranceCompany(String insuranceCompany);

    List<CollectionInfo> findByCollectionDateBetween(String collectionDateFrom, String collectionDateTo);

    List<CollectionInfo> findByRecruitEmployeeCode(String recruitEmployeeCode);

    List<CollectionInfo> findByCollectionEmployeeCode(String collectionEmployeeCode);
}
