package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreRentMaster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface StoreRentMasterRepository extends JpaRepository<StoreRentMaster, StoreRentMaster.Id>, JpaSpecificationExecutor<StoreRentMaster> {}
