package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyBusinessDBBManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SyBusinessDBBManagementRepository extends JpaRepository<SyBusinessDBBManagement, SyBusinessDBBManagement.Id> {
    List<SyBusinessDBBManagement> findByAffiliatedBusinessUnit(String affiliatedBusinessUnit);
}
