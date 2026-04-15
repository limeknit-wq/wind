package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.IsINCOMECLOSE;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface IsINCOMECLOSERepository
        extends JpaRepository<IsINCOMECLOSE, IsINCOMECLOSE.Id>,
                JpaSpecificationExecutor<IsINCOMECLOSE> {

    List<IsINCOMECLOSE> findByAccyymm(String accyymm);
}
