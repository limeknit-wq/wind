package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreAssetEquipmentManagementBusinessD;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface StoreAssetEquipmentManagementBusinessDRepository extends JpaRepository<StoreAssetEquipmentManagementBusinessD, Long>, JpaSpecificationExecutor<StoreAssetEquipmentManagementBusinessD> {
    List<StoreAssetEquipmentManagementBusinessD> findByAffiliatedBusinessUnit(String affiliatedBusinessUnit);
}
