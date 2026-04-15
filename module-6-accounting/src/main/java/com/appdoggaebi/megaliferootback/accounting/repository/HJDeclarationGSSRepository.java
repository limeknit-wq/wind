package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationGSS;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

public interface HJDeclarationGSSRepository
        extends JpaRepository<HJDeclarationGSS, HJDeclarationGSS.Id>,
                JpaSpecificationExecutor<HJDeclarationGSS> {
}
