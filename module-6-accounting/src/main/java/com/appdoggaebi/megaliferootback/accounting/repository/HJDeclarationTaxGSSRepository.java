package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationTaxGSS;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

public interface HJDeclarationTaxGSSRepository
        extends JpaRepository<HJDeclarationTaxGSS, HJDeclarationTaxGSS.Id>,
                JpaSpecificationExecutor<HJDeclarationTaxGSS> {
}
