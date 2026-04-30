package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreAssetEquipmentManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface StoreAssetEquipmentManagementRepository extends JpaRepository<StoreAssetEquipmentManagement, Long>, JpaSpecificationExecutor<StoreAssetEquipmentManagement> {
}
