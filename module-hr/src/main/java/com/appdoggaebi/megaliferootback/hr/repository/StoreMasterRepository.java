package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface StoreMasterRepository extends JpaRepository<StoreMaster, String>, JpaSpecificationExecutor<StoreMaster> {

    List<StoreMaster> findByDirectStoreCode(String directStoreCode);

    List<StoreMaster> findByStoreClassification(String storeClassification);

    List<StoreMaster> findByCompanyCode(String companyCode);

    List<StoreMaster> findByChannel(String channel);

    List<StoreMaster> findByHeadquartersCode(String headquartersCode);

    List<StoreMaster> findByBusinessUnitCode(String businessUnitCode);

    List<StoreMaster> findByBranchCode(String branchCode);

    List<StoreMaster> findBySubBranchCode(String subBranchCode);

    List<StoreMaster> findByUseYn(String useYn);

    List<StoreMaster> findByStoreNameContaining(String storeName);
}
